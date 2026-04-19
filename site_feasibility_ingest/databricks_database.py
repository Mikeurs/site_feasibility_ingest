"""Database class to manage a single pyodbc database connection."""

# pylint: disable=missing-function-docstring
# pylint: disable=duplicate-code
import logging
import pandas as pd
from databricks import sql


class DatabricksDatabase:
    """Generic class to manage a database connection with pyodbc.
    Inherit from this class for a particular database.
    """

    def __init__(self,server_hostname,http_path,access_token):
        self.logger = logging.getLogger(self.__class__.__name__)
        self._conn = sql.connect(server_hostname=server_hostname,
                                http_path=http_path,
                                access_token=access_token)
        self.logger.info("Database connected")
        self._cursor = self._conn.cursor()

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.close()

    @property
    def connection(self):
        return self._conn

    @property
    def cursor(self):
        return self._cursor

    def commit(self):
        self.connection.commit()

    def close(self, commit=True):
        if commit:
            self.commit()
        self.connection.close()

    # pylint: disable=redefined-outer-name
    def execute(self, sql, params=None):
        """Execute a database query with logging."""
        collapsed_query_str = " ".join(sql.split())
        try:
            self.cursor.execute(sql, params or ())
        except Exception as e:
            self.logger.exception(e, extra={"query": collapsed_query_str})
            raise
        self.logger.debug(
            "Query executed successfully", extra={"query": collapsed_query_str}
        )

    def fetchall(self, df=False):
        rows = self.cursor.fetchall()
        if df:
            return self.to_pd(rows)
        return rows

    def fetchmany(self, n, df=False):
        rows = self.cursor.fetchmany(n)
        if df:
            return self.to_pd(rows)
        return rows

    # pylint: disable=redefined-outer-name
    def query(self, sql, params=None, df=False):
        self.execute(sql, params or ())
        return self.fetchall(df=df)

    def to_pd(self, rows) -> pd.DataFrame:
        """Convert list of rows from the cursor to pandas DataFrame"""
        if not rows:
            return pd.DataFrame()
        columns = [col[0] for col in self.cursor.description]
        return pd.DataFrame.from_records(rows, columns=columns, coerce_float=True)

    def get_row_count(self, schema: str, table: str):
        return self.query(f"SELECT COUNT(*) FROM {schema}.{table}")[0][0]

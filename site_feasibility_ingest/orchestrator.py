"""Orchestrate the ingestion process."""

import logging
import getpass
import datetime
from typing import Union
from site_feasibility_ingest.oracle_database import OracleDatabase
from site_feasibility_ingest.pyodbc_database import PyodbcDatabase
from site_feasibility_ingest.postgres_database import PsycopgDatabase
from site_feasibility_ingest.status import Status

logger = logging.getLogger("orchestrator")


def orchestrate(config: dict, secrets: dict) -> None:
    """Orchestrate the ingestion process

    Args:
        config (dict): Config data to use for this run
        secrets (dict): Secrets/credentials
    """

    # Connect to status database
    Status.connect("site_feasibility_ingest", secrets["status_connection_str"])

    # Connect to target staging database
    staging = PsycopgDatabase(secrets["poc_site_feasibility"])

    for source_name, query_list in config["queries"].items():
        queries = [x for x in query_list if x["active"]]
        if len(queries) == 0:
            continue

        logger.info(f"Starting ingestion for {source_name} database queries")

        # Connect to source
        source: Union[PyodbcDatabase, OracleDatabase]
        if source_name == "CEDAR":
            source = OracleDatabase(secrets["cedar_connection"])
            source.execute("BEGIN APPS.INIT_GVA('CTMS_CDA'  ,'', 'NA/Dummy'); END;")
        elif source_name == "ClinicalAnalytics":
            source = PyodbcDatabase(secrets["clinicalanalytics_connection_str"])
        elif source_name == "DSDI_DEV":
            source = PyodbcDatabase(secrets["dsdi_dev_connection_str"])
        else:
            raise ValueError("Unrecognized source database in config")

        # Ingest each query for this source
        for i, query in enumerate(queries, 1):
            query_status = Status(query["target_table"])
            logger.info(
                f"Beginning ingestion on query {query['target_table']} "
                f"({i} of {len(queries)} for {source_name})"
            )
            # pylint: disable=broad-exception-caught
            # Catch any exception for the given query, log it, and move to the next
            try:
                # Query data from source database
                with open(query["file"], "r", encoding="utf8") as f:
                    sql = f.read()
                logger.info(f"Querying and fetching all data from {source_name}")
                result = source.query(sql)
                if len(result) == 0:
                    raise RuntimeError(
                        f"No data returned from {source_name} database"
                        f" for query {query['target_table']}"
                    )
                query_status["row_count"] = len(result)

                # Load to target database
                update_control(staging, query["target_table"], False)
                logger.info(f"Truncating and reloading {query['target_table']}")
                staging.execute(
                    f"TRUNCATE TABLE {query['target_schema']}.{query['target_table']}"
                )
                staging.copy_from(result, query["target_schema"], query["target_table"])
                staging.commit()
                query_status.did_work()

                # Verify row counts are equal
                logger.info(
                    f"Verifying row counts in {query['target_table']} are equal to dataframe"
                )
                target_count = staging.get_row_count(
                    query["target_schema"], query["target_table"]
                )
                if len(result) != target_count:
                    raise RuntimeError(
                        f"Verification failed. Target table {query['target_table']} has "
                        f"{target_count} rows but query result had {len(result)} rows."
                    )
                logger.info(
                    "Verification passed. Both query result and "
                    f"target table have {target_count} rows."
                )
            except Exception as e:
                logger.exception(e)
                logger.warning(
                    f"Ingestion failed for query {query['target_table']}"
                    f" from {source_name} database"
                )
                query_status.error(repr(e))
                staging.connection.rollback()
            else:
                logger.info(f"Ingestion complete for {query['target_table']}")

            update_control(staging, query["target_table"], True)
            query_status.write()

        source.close()

    staging.close()
    Status.write_process_status()
    Status.close()


def update_control(database: PsycopgDatabase, table: str, load_status: bool):
    """Set the status for a table in the control table

    Args:
        database (PsycopgDatabase): database connection
        table (str): Name of table (schema not included)
        load_status (bool): status to set (set to False during update)
    """
    user = getpass.getuser()
    timestamp = datetime.datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
    query = f"""
    INSERT INTO feasibility_import.load_control  
    VALUES ('{table}', {int(load_status)}::bit(1), '{user}', '{timestamp}')
    ON CONFLICT (process_name) DO UPDATE SET 
    load_status = {int(load_status)}::bit(1), etl_by = '{user}', etl_at = '{timestamp}'
    """
    database.execute(query)
    database.commit()
    logger.info(f"Control table updated: {table} set to {load_status=}")

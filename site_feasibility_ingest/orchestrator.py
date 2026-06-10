"""Orchestrate the ingestion process."""

import logging
import getpass
import datetime
from typing import Union
from site_feasibility_ingest.oracle_database import OracleDatabase
from site_feasibility_ingest.pyodbc_database import PyodbcDatabase
from site_feasibility_ingest.postgres_database import PsycopgDatabase
from site_feasibility_ingest.databricks_database import DatabricksDatabase
from site_feasibility_ingest.status import Status
from site_feasibility_ingest.read_smartsheet import get_smartsheet
from site_feasibility_ingest.read_xlsx import get_kri_xlsx_data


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
    staging = PsycopgDatabase(secrets["feasibility_connection_str"])

    for source_name, query_list in config["queries"].items():
        queries = [x for x in query_list if x["active"]]
        if len(queries) == 0:
            continue

        logger.info(f"Starting ingestion for {source_name} database queries")

        # Connect to source
        source: Union[PyodbcDatabase, OracleDatabase, DatabricksDatabase]
        if source_name == "CEDAR":
            source = OracleDatabase(secrets["cedar_connection"])
            source.execute("BEGIN APPS.INIT_GVA('CTMS_CDA'  ,'', 'NA/Dummy'); END;")
        elif source_name == "ClinicalAnalytics":
            source = PyodbcDatabase(secrets["clinicalanalytics_connection_str"])
        elif source_name == "EU_EDW":
            source = PyodbcDatabase(secrets["eu_edw_connection_str"])
        elif source_name == "ODR":
            server_hostname = config['databricks']["server_hostname"]
            http_path = config['databricks']["http_path"]
            access_token = secrets[config['databricks']["access_token"]]
            source = DatabricksDatabase(server_hostname,http_path,access_token)
            source.execute(f"USE CATALOG {config['databricks']['catalog']}")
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
                #logger.info(f"dataframe type is {type(result)}")
                # Writing to the target database
                staging.copy_from(result, query["target_schema"], query["target_table"])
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

                staging.commit()
                query_status.did_work()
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

    # Ingest Smartsheets
    logger.info("Starting ingestion for smartsheets")
    for sheet in [x for x in config["smartsheets"] if x["active"]]:
        try:
            sheet_status = Status(sheet["target_table"])
            result = get_smartsheet(secrets["smartsheet_key"], sheet)
            update_control(staging, sheet["target_table"], False)
            logger.info(f"Truncating and reloading {sheet['target_table']}")
            staging.execute(
                f"TRUNCATE TABLE {sheet['target_schema']}.{sheet['target_table']}"
            )
            staging.copy_from(result, sheet["target_schema"], sheet["target_table"])

            # Verify row counts are equal
            logger.info(
                f"Verifying row counts in {sheet['target_table']} are equal to dataframe"
            )
            target_count = staging.get_row_count(
                sheet["target_schema"], sheet["target_table"]
            )
            if len(result) != target_count:
                raise RuntimeError(
                    f"Verification failed. Target table {sheet['target_table']} has "
                    f"{target_count} rows but API result had {len(result)} rows."
                )
            sheet_status["row_count"] = len(result)
            logger.info(
                "Verification passed. Both API result and "
                f"target table have {target_count} rows."
            )

            staging.commit()
            sheet_status.did_work()
        except Exception as e:
            logger.exception(e)
            logger.warning(f"Ingestion failed for smartsheet {sheet['target_table']}")
            sheet_status.error(repr(e))
            staging.connection.rollback()
        else:
            logger.info(f"Ingestion complete for smartsheet {sheet['target_table']}")

        update_control(staging, sheet["target_table"], True)
        sheet_status.write()

    # Ingest XLSX files
    logger.info("Starting ingestion for XLSX files")
    try:
        xlsx_status = Status("kri excel files")
        target_schema = "feasibility_import"
        target_table = "kri_xlsx"
        result = get_kri_xlsx_data(config)
        update_control(staging, target_table, False)
        logger.info(f"Truncating and reloading {target_table}")
        staging.execute(f"TRUNCATE TABLE {target_schema}.{target_table}")
        staging.copy_from(result, target_schema, target_table)

        # Verify row counts are equal
        logger.info(f"Verifying row counts in {target_table} are equal to dataframe")
        target_count = staging.get_row_count(target_schema, target_table)
        if len(result) != target_count:
            raise RuntimeError(
                f"Verification failed. Target table {target_table} has "
                f"{target_count} rows but API result had {len(result)} rows."
            )
        xlsx_status["row_count"] = len(result)
        logger.info(
            "Verification passed. Both xlsx file and "
            f"target table have {target_count} rows."
        )

        staging.commit()
        xlsx_status.did_work()
    except Exception as e:
        logger.exception(e)
        logger.warning(f"Ingestion failed for file {target_table}")
        xlsx_status.error(repr(e))
        staging.connection.rollback()
    else:
        logger.info(f"Ingestion complete for file {target_table}")

    update_control(staging, target_table, True)
    xlsx_status.write()

    # Run stored procedure to refresh views
    logger.info("Calling stored procedure refresh_views()")
    try:
        proc_status = Status("stored procedure refresh_views()")
        staging.execute("CALL feasibility_import.refresh_views()")
        staging.commit()
        proc_status.did_work()
    except Exception as e:
        logger.exception(e)
        logger.warning("Call to stored procedure refresh_views() failed")
        proc_status.error(repr(e))
        staging.connection.rollback()
    else:
        logger.info("Stored procedure refresh_views() ran successfully")
    proc_status.write()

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

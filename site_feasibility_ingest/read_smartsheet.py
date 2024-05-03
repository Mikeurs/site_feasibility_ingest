"""Read smartsheet data from smartsheet api"""
import logging
import smartsheet

logger = logging.getLogger("smartsheet")


def get_smartsheet(api_key: str, sheet: dict) -> list[tuple]:
    """Get smartsheet data

    Args:
        api_key (str): Smartsheet API Key
        sheet (dict): Config data (sheet id, target_table)

    Returns:
        list[tuple]: List of rows from the sheet
    """
    logger.info(f"Smartsheet API request for sheet {sheet['target_table']}")
    smart = smartsheet.Smartsheet(api_key)
    smart.errors_as_exceptions(True)
    sheet_obj = smart.Sheets.get_sheet(sheet_id=sheet["id"])
    return [tuple(cell.value for cell in row.cells) for row in sheet_obj.rows]

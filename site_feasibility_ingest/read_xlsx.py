"""Read and transform xlsx data from bgcrh"""
import pandas as pd


def get_kri_xlsx_data(config: dict) -> list[tuple]:
    """Reads, transforms, returns KRI xlsx data from bgcrh

    Args:
        config (dict): Config data from orchestrator

    Returns:
        list[tuple]: data to insert to database
    """
    # Get score table
    df = pd.read_excel(config["files"]["kri_score"]["filepath"])
    df = df.rename(columns={"Protocol Site Row Id#": "ctms_site_row_id"})
    df = df[["ctms_site_row_id", "KRIName", "KRIValue", "Percentile", "Score"]]
    df["ctms_site_row_id"] = df["ctms_site_row_id"].astype(str)
    df["KRIName"] = df["KRIName"].astype(str)
    df["KRIValue"] = pd.to_numeric(df["KRIValue"], errors="coerce")
    df["Percentile"] = pd.to_numeric(df["Percentile"], errors="coerce")
    df["Score"] = pd.to_numeric(df["Score"], errors="coerce")
    score = df.drop_duplicates()

    # Get errate table
    df = pd.read_excel(config["files"]["kri_errate"]["filepath"])
    df = df.rename(columns={"Protocol Site Row Id#": "ctms_site_row_id"})
    df = df[["ctms_site_row_id", "KRIName", "KRIValue", "Percentile", "Score"]]
    df["ctms_site_row_id"] = df["ctms_site_row_id"].astype(str)
    df["KRIName"] = df["KRIName"].astype(str)
    df["KRIValue"] = pd.to_numeric(df["KRIValue"], errors="coerce")
    df["Percentile"] = pd.to_numeric(df["Percentile"], errors="coerce")
    df["Score"] = pd.to_numeric(df["Score"], errors="coerce")
    errate = df.drop_duplicates()

    # Concat/row bind the tables and return list of tuples
    joined = pd.concat([score, errate])
    return list(joined.itertuples(index=False, name=None))

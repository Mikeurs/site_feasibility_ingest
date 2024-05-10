"""Read and transform xlsx data from bgcrh"""
import pandas as pd


def get_kri_xlsx_data() -> list[tuple]:
    """Reads, transforms, returns KRI xlsx data from bgcrh"""
    # Get score table
    df = pd.read_excel(
        "/mnt/usrfiles/bgcrh/csm/ad_hoc/site_quality/dev/reports/kri/kri_score.xlsx"
    )
    df = df.rename(columns={"Protocol Site Row Id#": "ctms_site_row_id"})
    df = df[["ctms_site_row_id", "KRIName", "KRIValue", "Percentile", "Score"]]
    df["ctms_site_row_id"] = df["ctms_site_row_id"].astype(str)
    df["KRIName"] = df["KRIName"].astype(str)
    df["KRIValue"] = pd.to_numeric(df["KRIValue"], errors="coerce")
    df["Percentile"] = pd.to_numeric(df["Percentile"], errors="coerce")
    df["Score"] = pd.to_numeric(df["Score"], errors="coerce")
    score = df.drop_duplicates()

    # Get errate table
    df = pd.read_excel(
        "/mnt/usrfiles/bgcrh/csm/ad_hoc/site_quality/dev/reports/kri/kri_errate.xlsx"
    )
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

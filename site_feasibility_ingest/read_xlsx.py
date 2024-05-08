"""Read and transform xlsx data from bgcrh"""
import pandas as pd


def get_kri_xlsx_data() -> list[tuple]:
    """Reads, transforms, returns KRI xlsx data from bgcrh"""
    # Get score table
    df = pd.read_excel(
        "/mnt/usrfiles/bgcrh/csm/ad_hoc/site_quality/dev/reports/kri/kri_score.xlsx"
    )
    df = df.rename(columns={"Protocol Site Row Id#": "ctms_site_row_id"})
    df = df[
        (df["Study"] != "BGB-290-303_JP")
        & (df["ctms_site_row_id"] != "1-NNKVP")
        & (df["Investigator"].notnull())
    ]
    df = df[["ctms_site_row_id", "KRIName", "KRIValue"]].drop_duplicates()
    score = df.pivot(columns="KRIName", values="KRIValue", index="ctms_site_row_id")

    # Get errate table
    df = pd.read_excel(
        "/mnt/usrfiles/bgcrh/csm/ad_hoc/site_quality/dev/reports/kri/kri_errate.xlsx"
    )
    df = df.rename(
        columns={"Protocol Site Row Id#": "ctms_site_row_id", "KRIValue": "ERRATE"}
    )
    df["ERRATE"] = df["ERRATE"].astype(str)
    errate = (
        df[["ctms_site_row_id", "ERRATE"]]
        .drop_duplicates()
        .set_index("ctms_site_row_id")
    )

    # Join the tables and return list of tuples
    joined = errate.join(score, on="ctms_site_row_id", how="left")
    return list(joined.itertuples(index=True, name=None))

from pathlib import Path
from urllib.request import urlopen
from zipfile import is_zipfile
from io import BytesIO

raw = Path(__file__).resolve().parent / "data/raw"
raw.mkdir(parents=True, exist_ok=True)
fed = "https://www.newyorkfed.org/medialibrary/interactives/householdcredit/data/xls/"
for name in ["hhd_c_report_2026q3.xlsx", "area_report_by_year.xlsx", "UNRATE.csv", "CPIAUCSL.csv"]:
    url = fed + name if name.endswith("xlsx") else "https://fred.stlouisfed.org/graph/fredgraph.csv?id=" + name[:-4]
    try:
        with urlopen(url, timeout=35) as response:
            data = response.read()
        if not (is_zipfile(BytesIO(data)) if name.endswith("xlsx") else name[:-4].encode() in data[:100]):
            raise ValueError("Unexpected file format")
        (raw/name).write_bytes(data)
        print(name, len(data))
    except Exception as e:
        print(name, e)

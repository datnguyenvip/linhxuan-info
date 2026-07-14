from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]

EXCEL_PATH = PROJECT_ROOT / "database" / "Danh_muc_du_lieu_Linh_Xuan_Smart_Map.xlsx"
OUTPUT_JSON_PATH = PROJECT_ROOT / "assets" / "data" / "hydrants.json"
LOG_DIR = PROJECT_ROOT / "tools" / "data_engine" / "logs"

SHEET_HYDRANTS = "Tru_nuoc_chua_chay"

APP_NAME = "LINH XUAN DATA ENGINE"
VERSION = "1.0.0"

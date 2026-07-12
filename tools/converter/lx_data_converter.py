#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
LX Data Converter
Convert Linh Xuan Smart Map master Excel into JSON files for Flutter.

Input : database/Danh_muc_du_lieu_Linh_Xuan_Smart_Map.xlsx
Output: assets/data/hydrants.json

No external Python packages required.
"""

from __future__ import annotations

import json
import re
import sys
import unicodedata
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
REL_NS = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}"
PKG_REL_NS = "{http://schemas.openxmlformats.org/package/2006/relationships}"

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_INPUT = PROJECT_ROOT / "database" / "Danh_muc_du_lieu_Linh_Xuan_Smart_Map.xlsx"
DEFAULT_OUTPUT = PROJECT_ROOT / "assets" / "data" / "hydrants.json"
DEFAULT_SUMMARY = PROJECT_ROOT / "database" / "export" / "hydrants_summary.json"
SHEET_NAME = "Tru_nuoc_chua_chay"

REQUIRED_COLUMNS = [
    "id",
    "asset_type",
    "ten_hien_thi",
    "ma_tru",
    "tinh_trang",
    "khu_pho",
    "dia_chi",
    "latitude",
    "longitude",
    "loai_tru",
    "don_vi_quan_ly",
    "nguoi_phu_trach",
]


def strip_accents(text: str) -> str:
    text = str(text or "").replace("đ", "d").replace("Đ", "D")
    text = unicodedata.normalize("NFD", text)
    text = "".join(ch for ch in text if unicodedata.category(ch) != "Mn")
    return unicodedata.normalize("NFC", text)


def normalize_search_text(text: str) -> str:
    text = strip_accents(str(text or "")).lower()
    text = re.sub(r"[^a-z0-9]+", " ", text)
    return re.sub(r"\s+", " ", text).strip()


def col_to_index(cell_ref: str) -> int:
    letters = re.match(r"([A-Z]+)", cell_ref).group(1)
    value = 0
    for ch in letters:
        value = value * 26 + (ord(ch) - ord("A") + 1)
    return value - 1


def get_shared_strings(zf: zipfile.ZipFile) -> List[str]:
    if "xl/sharedStrings.xml" not in zf.namelist():
        return []
    root = ET.fromstring(zf.read("xl/sharedStrings.xml"))
    values: List[str] = []
    for si in root.findall(NS + "si"):
        parts: List[str] = []
        for t in si.iter(NS + "t"):
            parts.append(t.text or "")
        values.append("".join(parts))
    return values


def get_sheet_path(zf: zipfile.ZipFile, sheet_name: str) -> str:
    workbook = ET.fromstring(zf.read("xl/workbook.xml"))
    rels = ET.fromstring(zf.read("xl/_rels/workbook.xml.rels"))

    rid_to_target: Dict[str, str] = {}
    for rel in rels.findall(PKG_REL_NS + "Relationship"):
        rid_to_target[rel.attrib["Id"]] = rel.attrib["Target"]

    for sheet in workbook.findall(".//" + NS + "sheet"):
        if sheet.attrib.get("name") == sheet_name:
            rid = sheet.attrib.get(REL_NS + "id")
            target = rid_to_target[rid]
            if target.startswith("/"):
                return target.lstrip("/")
            return "xl/" + target

    available = [s.attrib.get("name") for s in workbook.findall(".//" + NS + "sheet")]
    raise ValueError(f"Sheet '{sheet_name}' not found. Available sheets: {available}")


def cell_value(cell: ET.Element, shared_strings: List[str]) -> str:
    cell_type = cell.attrib.get("t")
    value_node = cell.find(NS + "v")
    inline_node = cell.find(NS + "is")

    if cell_type == "inlineStr" and inline_node is not None:
        return "".join(t.text or "" for t in inline_node.iter(NS + "t")).strip()

    if value_node is None:
        return ""

    raw = value_node.text or ""
    if cell_type == "s":
        return shared_strings[int(raw)].strip() if raw else ""
    return raw.strip()


def read_sheet_rows(xlsx_path: Path, sheet_name: str) -> List[List[str]]:
    with zipfile.ZipFile(xlsx_path) as zf:
        shared_strings = get_shared_strings(zf)
        sheet_path = get_sheet_path(zf, sheet_name)
        root = ET.fromstring(zf.read(sheet_path))

        rows: List[List[str]] = []
        for row in root.findall(".//" + NS + "row"):
            values_by_col: Dict[int, str] = {}
            max_col = -1
            for cell in row.findall(NS + "c"):
                ref = cell.attrib.get("r", "A1")
                col_idx = col_to_index(ref)
                max_col = max(max_col, col_idx)
                values_by_col[col_idx] = cell_value(cell, shared_strings)
            if max_col >= 0:
                rows.append([values_by_col.get(i, "") for i in range(max_col + 1)])
        return rows


def as_float(value: str) -> Optional[float]:
    value = str(value or "").strip().replace(",", ".")
    if not value:
        return None
    try:
        return float(value)
    except ValueError:
        return None


def truthy(value: str) -> bool:
    value = normalize_search_text(value)
    return value in {"1", "true", "yes", "y", "co", "hien thi", "x"}


def priority_from_status(status: str) -> str:
    normalized = normalize_search_text(status)
    if "hu hong" in normalized or "hong" in normalized:
        return "Cao"
    if "can kiem tra" in normalized or "kiem tra" in normalized:
        return "Trung bình"
    return "Thấp"


def build_search_keywords(parts: List[str]) -> str:
    raw = " ".join(str(p or "") for p in parts)
    normalized = normalize_search_text(raw)

    # Add compact variants: TN-119 -> tn119, KP 5 -> kp5
    compact_tokens = []
    for token in re.findall(r"[a-zA-Z]+[-\s]*\d+", strip_accents(raw)):
        compact_tokens.append(normalize_search_text(token).replace(" ", ""))

    # Add common quarter forms
    quarter_match = re.search(r"kp\s*-?\s*(\d+)", normalized)
    if quarter_match:
        n = quarter_match.group(1)
        compact_tokens.extend([f"kp{n}", f"kp {n}", f"khu pho {n}"])

    merged = normalized + " " + " ".join(compact_tokens)
    return re.sub(r"\s+", " ", merged).strip()


def convert_hydrants(xlsx_path: Path) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    rows = read_sheet_rows(xlsx_path, SHEET_NAME)
    if not rows:
        raise ValueError("No rows found in sheet.")

    headers = [str(h).strip() for h in rows[0]]
    header_map = {h: i for i, h in enumerate(headers) if h}
    missing = [c for c in REQUIRED_COLUMNS if c not in header_map]
    if missing:
        raise ValueError(f"Missing required columns: {missing}")

    def get(row: List[str], col: str) -> str:
        idx = header_map.get(col)
        if idx is None or idx >= len(row):
            return ""
        return str(row[idx]).strip()

    hydrants: List[Dict[str, Any]] = []
    errors: List[Dict[str, Any]] = []

    for row_number, row in enumerate(rows[1:], start=2):
        asset_type = get(row, "asset_type")
        if normalize_search_text(asset_type) != "hydrant":
            continue

        code = get(row, "ma_tru") or get(row, "id")
        if not code:
            continue

        lat = as_float(get(row, "latitude"))
        lng = as_float(get(row, "longitude"))
        if lat is None or lng is None:
            errors.append({"row": row_number, "code": code, "error": "missing_or_invalid_coordinates"})
            continue

        status = get(row, "tinh_trang") or "Chưa cập nhật"
        quarter = get(row, "khu_pho") or "Chưa cập nhật"
        address = get(row, "dia_chi") or "Chưa cập nhật"
        name = get(row, "ten_hien_thi") or f"{code} - Trụ nước"
        type_ = get(row, "loai_tru") or "Chưa cập nhật"
        management_unit = get(row, "don_vi_quan_ly") or "Chưa cập nhật"
        person_in_charge = get(row, "nguoi_phu_trach") or "Chưa cập nhật"
        note = get(row, "ghi_chu") or "Không có"

        photos = [
            get(row, "anh_hien_truong_1"),
            get(row, "anh_hien_truong_2"),
            get(row, "anh_hien_truong_3"),
        ]
        photos = [p for p in photos if p]
        if not photos:
            photos = ["assets/images/logo_linh_xuan.png"]

        visible_raw = get(row, "hien_thi_tren_app")
        visible = True if visible_raw == "" else truthy(visible_raw)

        search_keywords = get(row, "search_keywords")
        if not search_keywords:
            search_keywords = build_search_keywords([
                get(row, "id"), code, name, status, quarter, address, type_, management_unit, person_in_charge
            ])
        else:
            search_keywords = build_search_keywords([search_keywords, code, quarter, address])

        hydrants.append({
            "id": get(row, "id") or code,
            "assetType": "hydrant",
            "code": code,
            "name": name,
            "status": status,
            "priority": priority_from_status(status),
            "quarter": quarter,
            "address": address,
            "type": type_,
            "latitude": lat,
            "longitude": lng,
            "managementUnit": management_unit,
            "personInCharge": person_in_charge,
            "phone": get(row, "sdt_phu_trach") or "Chưa cập nhật",
            "lastInspectionDate": get(row, "ngay_kiem_tra_gan_nhat"),
            "nextMaintenanceDate": get(row, "ngay_bao_tri_tiep_theo"),
            "waterPressure": get(row, "ap_luc_nuoc") or "Chưa cập nhật",
            "pipeSize": get(row, "kich_thuoc_ong") or "Chưa cập nhật",
            "photos": photos,
            "googleMapsUrl": get(row, "google_maps_url") or f"https://www.google.com/maps/search/?api=1&query={lat},{lng}",
            "directionsUrl": get(row, "chi_duong_url") or f"https://www.google.com/maps/dir/?api=1&destination={lat},{lng}",
            "task": get(row, "viec_can_lam") or "Theo dõi định kỳ",
            "note": note,
            "visible": visible,
            "updatedAt": get(row, "cap_nhat_cuoi"),
            "searchKeywords": search_keywords,
        })

    summary = {
        "sheet": SHEET_NAME,
        "totalHydrants": len(hydrants),
        "coordinateErrors": errors,
        "statusCounts": {},
        "quarterCounts": {},
    }
    for item in hydrants:
        summary["statusCounts"][item["status"]] = summary["statusCounts"].get(item["status"], 0) + 1
        summary["quarterCounts"][item["quarter"]] = summary["quarterCounts"].get(item["quarter"], 0) + 1

    return hydrants, summary


def main() -> int:
    input_path = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_INPUT
    output_path = Path(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_OUTPUT
    summary_path = DEFAULT_SUMMARY

    if not input_path.exists():
        print(f"ERROR: Excel file not found: {input_path}", file=sys.stderr)
        return 1

    output_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.parent.mkdir(parents=True, exist_ok=True)

    hydrants, summary = convert_hydrants(input_path)

    output_path.write_text(json.dumps(hydrants, ensure_ascii=False, indent=2), encoding="utf-8")
    summary_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")

    print("LX Data Converter completed")
    print(f"Input : {input_path}")
    print(f"Output: {output_path}")
    print(f"Summary: {summary_path}")
    print(f"Hydrants: {len(hydrants)}")
    if summary["coordinateErrors"]:
        print(f"Coordinate errors: {len(summary['coordinateErrors'])}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

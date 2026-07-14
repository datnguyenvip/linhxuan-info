from openpyxl import load_workbook

from config import EXCEL_PATH, SHEET_HYDRANTS


def clean(value):
    if value is None:
        return ""
    return str(value).strip()


def to_number(value):
    text = clean(value).replace(",", ".")
    try:
        return float(text)
    except ValueError:
        return 0.0


def get_value(row, headers, keys, fallback=""):
    for key in keys:
        if key in headers:
            index = headers[key]
            if index < len(row):
                value = clean(row[index])
                return value if value else fallback
    return fallback


def priority_from_text(text):
    text = clean(text).lower()
    if "cao" in text or "hư" in text or "sửa" in text or "khẩn" in text:
        return "Cao"
    if "trung" in text or "kiểm" in text or "bảo trì" in text:
        return "Trung bình"
    return "Thấp"


def load_hydrants_from_excel():
    if not EXCEL_PATH.exists():
        raise FileNotFoundError(f"Khong tim thay Excel Master: {EXCEL_PATH}")

    workbook = load_workbook(EXCEL_PATH, data_only=True)
    if SHEET_HYDRANTS not in workbook.sheetnames:
        raise ValueError(f"Khong tim thay sheet: {SHEET_HYDRANTS}")

    sheet = workbook[SHEET_HYDRANTS]
    header_row = [clean(cell.value) for cell in sheet[1]]
    headers = {name: index for index, name in enumerate(header_row) if name}

    hydrants = []
    skipped = []

    for row_index, row_cells in enumerate(sheet.iter_rows(min_row=2, values_only=True), start=2):
        row = list(row_cells)
        code = get_value(row, headers, ["ma_tru", "code", "Mã trụ", "Ma tru", "id"])
        if not code:
            continue

        visible = get_value(row, headers, ["hien_thi_tren_app", "visible", "Hiển thị"], "true").lower()
        if visible in ["false", "0", "no", "không", "khong"]:
            skipped.append(f"Dong {row_index}: {code} bi an")
            continue

        latitude = to_number(get_value(row, headers, ["latitude", "lat", "vido", "vĩ độ", "Vi do"]))
        longitude = to_number(get_value(row, headers, ["longitude", "lng", "lon", "kinhdo", "kinh độ", "Kinh do"]))

        name = get_value(row, headers, ["ten_hien_thi", "name", "Tên hiển thị"], code)
        address = get_value(row, headers, ["dia_chi", "address", "Địa chỉ"], "Chưa cập nhật")
        quarter = get_value(row, headers, ["khu_pho", "quarter", "Khu phố"], "Chưa cập nhật")
        hydrant_type = get_value(row, headers, ["loai_tru", "type", "Loại trụ"], "Chưa cập nhật")
        status = get_value(row, headers, ["tinh_trang", "status", "Tình trạng"], "Bình thường")
        task = get_value(row, headers, ["viec_can_lam", "muc_uu_tien", "priority", "Việc cần làm"], "")

        photos = [
            get_value(row, headers, ["anh_hien_truong_1", "photo_1", "Ảnh 1"]),
            get_value(row, headers, ["anh_hien_truong_2", "photo_2", "Ảnh 2"]),
            get_value(row, headers, ["anh_hien_truong_3", "photo_3", "Ảnh 3"]),
        ]
        photos = [photo for photo in photos if photo]

        google_maps_url = get_value(
            row,
            headers,
            ["google_maps_url"],
            f"https://www.google.com/maps/search/?api=1&query={latitude},{longitude}",
        )
        directions_url = get_value(
            row,
            headers,
            ["chi_duong_url"],
            f"https://www.google.com/maps/dir/?api=1&destination={latitude},{longitude}",
        )

        hydrants.append({
            "id": get_value(row, headers, ["id"], code),
            "code": code,
            "name": name,
            "address": address,
            "quarter": quarter,
            "type": hydrant_type,
            "status": status,
            "priority": priority_from_text(task),
            "latitude": latitude,
            "longitude": longitude,
            "managementUnit": get_value(row, headers, ["don_vi_quan_ly", "managementUnit", "Đơn vị quản lý"], "Chưa cập nhật"),
            "personInCharge": get_value(row, headers, ["nguoi_phu_trach", "personInCharge", "Người phụ trách"], "Chưa cập nhật"),
            "phone": get_value(row, headers, ["sdt_phu_trach", "phone", "SĐT phụ trách"], "Chưa cập nhật"),
            "note": get_value(row, headers, ["ghi_chu", "note", "Ghi chú"], "Không có"),
            "photos": photos,
            "googleMapsUrl": google_maps_url,
            "directionsUrl": directions_url,
            "updatedAt": get_value(row, headers, ["cap_nhat_cuoi", "updatedAt"], ""),
        })

    return hydrants, skipped

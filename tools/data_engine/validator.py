from collections import Counter


def validate_hydrants(hydrants):
    errors = []
    warnings = []

    codes = [item.get("code", "").strip() for item in hydrants]
    duplicated_codes = [code for code, count in Counter(codes).items() if code and count > 1]

    for code in duplicated_codes:
        errors.append(f"{code}: trung ma tru")

    for item in hydrants:
        code = item.get("code", "UNKNOWN")

        if not code:
            errors.append("UNKNOWN: thieu ma tru")

        if not item.get("address") or item.get("address") == "Chưa cập nhật":
            errors.append(f"{code}: thieu dia chi")

        latitude = item.get("latitude", 0)
        longitude = item.get("longitude", 0)
        if latitude == 0 or longitude == 0:
            errors.append(f"{code}: thieu toa do")

        if not item.get("quarter") or item.get("quarter") == "Chưa cập nhật":
            warnings.append(f"{code}: chua co khu pho")

        if not item.get("status") or item.get("status") == "Chưa cập nhật":
            warnings.append(f"{code}: chua co tinh trang")

        if not item.get("type") or item.get("type") == "Chưa cập nhật":
            warnings.append(f"{code}: chua co loai tru")

        if not item.get("phone") or item.get("phone") == "Chưa cập nhật":
            warnings.append(f"{code}: chua co SDT phu trach")

    return errors, warnings

# Linh Xuan Data Engine

Công cụ chuyển dữ liệu từ Excel Master sang `assets/data/hydrants.json` cho ứng dụng Linh Xuân Smart Map.

## Quy trình

Excel Master → Validate → Generate JSON → Flutter App

## File đầu vào

`database/Danh_muc_du_lieu_Linh_Xuan_Smart_Map.xlsx`

Sheet đang sử dụng:

`Tru_nuoc_chua_chay`

## File đầu ra

`assets/data/hydrants.json`

## Cách chạy

Double-click:

`tools/data_engine/run_converter.bat`

Hoặc chạy bằng Terminal:

```bash
cd tools/data_engine
python main.py
```

## Yêu cầu

- Python 3.x
- openpyxl

Cài package:

```bash
python -m pip install -r requirements.txt
```

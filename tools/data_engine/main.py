from config import OUTPUT_JSON_PATH
from converter import load_hydrants_from_excel
from exporter import export_json
from logger import print_header, print_step, print_success, print_summary, print_warning, write_log
from validator import validate_hydrants


def main():
    print_header()

    print_step("Doc Excel Master...")
    hydrants, skipped = load_hydrants_from_excel()
    print_success(f"Doc thanh cong {len(hydrants)} tru nuoc.")

    if skipped:
        for item in skipped:
            print_warning(item)

    print_step("Kiem tra du lieu...")
    errors, warnings = validate_hydrants(hydrants)

    valid = len(hydrants) if not errors else max(len(hydrants) - len(errors), 0)
    print_summary(
        total=len(hydrants),
        valid=valid,
        errors=errors,
        warnings=warnings,
        output_path=OUTPUT_JSON_PATH,
    )

    log_path = write_log(
        total=len(hydrants),
        valid=valid,
        errors=errors,
        warnings=warnings,
        output_path=OUTPUT_JSON_PATH,
    )
    print_success(f"Da ghi log: {log_path}")

    if errors:
        raise Exception("Data validation failed. Vui long kiem tra Excel Master.")

    print_step("Xuat JSON...")
    export_json(hydrants, OUTPUT_JSON_PATH)
    print_success(f"Da tao: {OUTPUT_JSON_PATH}")
    print_success("DONE.")


if __name__ == "__main__":
    main()

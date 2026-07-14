from datetime import datetime
from pathlib import Path

from config import APP_NAME, VERSION, LOG_DIR


def print_header():
    print("")
    print("=" * 56)
    print(APP_NAME)
    print(f"Version: {VERSION}")
    print("=" * 56)


def print_step(message):
    print(f"\n>> {message}")


def print_success(message):
    print(f"[OK] {message}")


def print_warning(message):
    print(f"[WARN] {message}")


def print_error(message):
    print(f"[ERROR] {message}")


def print_summary(total, valid, errors, warnings, output_path):
    print("")
    print("=" * 56)
    print("VALIDATION SUMMARY")
    print("=" * 56)
    print(f"Time:      {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"Total:     {total}")
    print(f"Valid:     {valid}")
    print(f"Errors:    {len(errors)}")
    print(f"Warnings:  {len(warnings)}")
    print("-" * 56)

    if errors:
        print("\nERRORS")
        for item in errors:
            print(f"- {item}")

    if warnings:
        print("\nWARNINGS")
        for item in warnings[:50]:
            print(f"- {item}")
        if len(warnings) > 50:
            print(f"- ... con {len(warnings) - 50} canh bao khac")

    print("-" * 56)
    print(f"Output: {output_path}")
    print("=" * 56)


def write_log(total, valid, errors, warnings, output_path):
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log_path = LOG_DIR / f"{datetime.now().strftime('%Y-%m-%d')}.log"
    lines = [
        "=" * 56,
        APP_NAME,
        f"Version: {VERSION}",
        f"Time: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        f"Total: {total}",
        f"Valid: {valid}",
        f"Errors: {len(errors)}",
        f"Warnings: {len(warnings)}",
        f"Output: {output_path}",
    ]
    if errors:
        lines.append("ERRORS:")
        lines.extend([f"- {item}" for item in errors])
    if warnings:
        lines.append("WARNINGS:")
        lines.extend([f"- {item}" for item in warnings])
    lines.append("")
    with log_path.open("a", encoding="utf-8") as f:
        f.write("\n".join(lines))
        f.write("\n")
    return log_path

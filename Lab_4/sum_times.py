import argparse
import re
from decimal import Decimal
from pathlib import Path

SECONDS_PATTERN = re.compile(r"(?<!\w)(\d+(?:\.\d+)?)\s*s\b", re.IGNORECASE)

def main():
    parser = argparse.ArgumentParser(
        description="Sum the 2nd, 3rd, and 5th time values in seconds."
    )
    parser.add_argument("input_file", type=Path, help="text file to read")
    args = parser.parse_args()

    try:
        text = args.input_file.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as exc:
        parser.error(f"could not read {args.input_file}: {exc}")

    seconds = [Decimal(value) for value in SECONDS_PATTERN.findall(text)]

    if len(seconds) < 5:
        parser.error(f"Found {len(seconds)} time values; expected at least 5.")

    total = sum((seconds[i] for i in (1, 2, 4)), Decimal("0"))
    print(total)


if __name__ == "__main__":
    main()
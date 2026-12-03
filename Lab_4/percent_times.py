import argparse
import re
from decimal import Decimal
from pathlib import Path

SECONDS_PATTERN = re.compile(r"(?<!\w)(\d+(?:\.\d+)?)\s*s\b", re.IGNORECASE)


def main():
    parser = argparse.ArgumentParser(
        description="Report kernel and loading times and their percentage."
    )
    parser.add_argument("input_file", type=Path, help="text file to read")
    args = parser.parse_args()

    try:
        text = args.input_file.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as exc:
        parser.error(f"could not read {args.input_file}: {exc}")

    times = [Decimal(value) for value in SECONDS_PATTERN.findall(text)]

    if len(times) < 4:
        parser.error(f"Found {len(times)} time values; expected at least 4.")

    loading_time = times[2]
    kernel_time = times[3]

    if loading_time == 0:
        parser.error("The loading time is zero; cannot calculate the percentage.")

    computation_rate = kernel_time / loading_time * 100

    print("For size 600 * 1000:")
    print(f"\t- The kernel time is {kernel_time} s")
    print(f"\t- The loading time is {loading_time} s")
    print(
        "\t- The floating point computation rate "
        f"(kernel time / loading time) is {computation_rate:.2f} %"
    )


if __name__ == "__main__":
    main()
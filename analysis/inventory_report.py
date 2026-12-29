"""Turn the CSV produced by Get-PcInventory.ps1 into a short action list."""
import argparse
import csv
import re
from collections import Counter
from datetime import datetime

DATE_FORMAT = "%Y-%m-%d %H:%M"
DISK = re.compile(r"(\S+) (\d+)GB total / (\d+)GB free")


def latest_per_computer(rows):
    """Keep only the newest row of each computer (the CSV is append-only)."""
    latest = {}
    for row in sorted(rows, key=lambda r: r["Date"]):
        latest[row["ComputerName"]] = row
    return list(latest.values())


def build_report(rows, min_ram, min_free_pct, max_uptime_days):
    lines = [f"Computers: {len(rows)}", "", "Operating systems:"]
    for name, count in Counter(r["OS"] for r in rows).most_common():
        lines.append(f"  {count:>3}  {name}")

    low_ram, low_disk, no_restart = [], [], []
    for r in rows:
        name = r["ComputerName"]
        if int(r["RamGB"]) < min_ram:
            low_ram.append(f"{name} ({r['RamGB']} GB)")
        for drive, total, free in DISK.findall(r["Disks"]):
            if int(total) and 100 * int(free) / int(total) < min_free_pct:
                low_disk.append(f"{name} {drive} ({free} of {total} GB free)")
        uptime = datetime.strptime(r["Date"], DATE_FORMAT) - datetime.strptime(r["LastBoot"], DATE_FORMAT)
        if uptime.days > max_uptime_days:
            no_restart.append(f"{name} ({uptime.days} days)")

    for title, items in (
        (f"Less than {min_ram} GB of RAM", low_ram),
        (f"Disk below {min_free_pct}% free", low_disk),
        (f"Not restarted for more than {max_uptime_days} days", no_restart),
    ):
        lines += ["", f"{title}: {len(items)}"] + [f"  - {item}" for item in items]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_file")
    parser.add_argument("--min-ram", type=int, default=8)
    parser.add_argument("--min-free-pct", type=int, default=15)
    parser.add_argument("--max-uptime-days", type=int, default=30)
    args = parser.parse_args()
    # utf-8-sig: Windows PowerShell 5.1 writes a byte order mark
    with open(args.csv_file, newline="", encoding="utf-8-sig") as handle:
        rows = latest_per_computer(csv.DictReader(handle))
    print(build_report(rows, args.min_ram, args.min_free_pct, args.max_uptime_days))


if __name__ == "__main__":
    main()

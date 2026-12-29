# Small-Office IT Runbook

![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-blue)
![Python](https://img.shields.io/badge/Python-3.10%2B-blue)

A practical, vendor-neutral runbook for running the IT of a small office (10-50 users): network layout, backups, user lifecycle, read-only PowerShell checks and a short Python report that turns the collected inventory into numbers a manager can act on.

Everything here is anonymized: no company names, real IP ranges, hostnames, credentials or client data. Treat it as a template and adapt the values.

## Contents

| Path | What it is |
|---|---|
| [`network/`](network/office-network-design.md) | Reference layout: VLANs, DHCP/DNS, fixed IPs, Wi-Fi, port forwarding, ISP failover |
| [`backup/`](backup/backup-restore-checklist.md) | Backup plan (3-2-1), weekly checks, restore test |
| [`users/`](users/onboarding-offboarding.md) | New user and leaver checklists (Active Directory / Microsoft 365) |
| [`incident/`](incident/network-down.md) | "The network is down" troubleshooting order |
| [`scripts/`](scripts) | PowerShell: PC inventory and network health check |
| [`analysis/`](analysis) | Python report built from the inventory CSV, with sample data |

## Features

- Inventory of each PC appended to one CSV (OS, CPU, RAM, disks, IP, last boot).
- Network health check: gateway, DNS server, internet and name resolution, with an exit code for scheduled tasks.
- Inventory report: machines per OS, low memory, disks running out of space, PCs not restarted for a long time.
- The scripts only read system information. They never change a system.

## How to Use

```powershell
# 1. Run on each PC
.\scripts\Get-PcInventory.ps1 -OutFile .\inventory.csv

# 2. Check the network
.\scripts\Test-NetworkHealth.ps1 -Gateway 192.168.10.1 -DnsServer 192.168.10.2

# 3. Build the report (standard library only)
python .\analysis\inventory_report.py .\inventory.csv
```

Try the report without collecting anything:

```powershell
python .\analysis\inventory_report.py .\analysis\sample_inventory.csv
```

## Principles

1. Document first, change second. Every change gets a date and a reason.
2. Backups do not count until a restore has been tested.
3. Least privilege: users are not local admins; admin accounts are separate and named.
4. Keep it boring: fixed IPs for servers and printers, DHCP for the rest, one VLAN per purpose.

## Skills Demonstrated

- Network design and troubleshooting for small offices
- Backup, restore testing and user lifecycle
- PowerShell for inventory and health checks
- Python to turn raw operational data into a decision list

## About

Maintained by Pedro Musculini (Curitiba, Brazil): IT and network work for small businesses, IT & Network Manager, data analysis. English C1. Open to relocation to Germany or the EU with visa sponsorship.
[LinkedIn](https://www.linkedin.com/in/pedro-musculini/)

## Contributing

Feedback and corrections are welcome as issues.

## License

[MIT](LICENSE)

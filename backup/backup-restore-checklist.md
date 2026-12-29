# Backup and Restore Checklist

## Plan (3-2-1)

- **3** copies of the data: the original plus two backups
- **2** different media: for example, a NAS or server disk and an external disk
- **1** copy off-site or offline: cloud storage or a disk kept outside the office

## What to back up

| Data | Where it lives | Frequency | Keep |
|---|---|---|---|
| File server shares | Server data volume | Daily, incremental | 30 days daily, 12 months monthly |
| Office application database | Server | Daily, before business hours | 30 days |
| Active Directory / system state | Domain controller | Weekly | 4 weeks |
| Mailboxes and documents (Microsoft 365) | Cloud | Third-party backup, daily | Per policy |
| Configs: firewall, switches, APs | Exported files | After every change | Last 10 versions |

Laptops: do not rely on them. Work files belong on the server or in a synced cloud folder.

## Weekly checks (10 minutes)

- [ ] Every job ran in the last 24 hours without errors
- [ ] Free space on the backup target is above 20%
- [ ] The offline/off-site copy is current (date of last copy)
- [ ] Alerts are reaching a real mailbox that somebody reads

## Monthly restore test (the one that matters)

1. Pick a random file, a random folder, and the application database.
2. Restore them to a **different location**, not over the original.
3. Open the files. Start the database and run one real query.
4. Record: date, what was restored, time it took, result.
5. If anything fails, fix it the same day and repeat the test.

## Twice a year

- [ ] Full restore of a server to a spare machine or virtual machine
- [ ] Check that the backup encryption key/password can be found without the person who set it
- [ ] Review retention against what the business needs now

## Recovery targets (agree with the owner in writing)

- **RPO** (how much data may be lost): example 24 hours
- **RTO** (how long the office may be down): example 4 business hours

## Incident: data loss

1. Stop writing to the affected volume.
2. Identify the last good backup and write down its date.
3. Restore to a new location first, compare, then put it back.
4. Record the cause and the fix in the change log.

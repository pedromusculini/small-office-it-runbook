# User Onboarding and Offboarding

Applies to Active Directory with Microsoft 365. Adapt names and groups.

## Onboarding (new employee)

Request from the manager: full name, role, start date, department, equipment needed, which shares and applications.

- [ ] Create the user in Active Directory using the naming standard (`first.last`)
- [ ] Place the user in the right OU and security groups (by role, not by person)
- [ ] Set a temporary password and force change at first sign-in
- [ ] Assign the Microsoft 365 license and create the mailbox
- [ ] Enable multi-factor authentication
- [ ] Prepare the PC: updates, antivirus, standard applications, disk encryption
- [ ] Map shares and printers through group policy, not by hand
- [ ] Give the user the short "security basics" page (passwords, phishing, where to save files)
- [ ] Add the equipment to the inventory sheet (serial, location, owner)
- [ ] Confirm with the user on day 1 that everything works

## Offboarding (leaver)

Request from the manager or HR: last working day, what happens to mail and files.

On the last day:
- [ ] Disable the AD account and reset its password (do not delete yet)
- [ ] Revoke Microsoft 365 sessions and sign out of all devices
- [ ] Remove from groups and VPN access
- [ ] Forward or share the mailbox with the manager as agreed
- [ ] Collect equipment, check it, and wipe it before reuse
- [ ] Transfer ownership of files, shared documents and calendars
- [ ] Remove the user from third-party applications

After 30 days (or per policy):
- [ ] Remove the license and delete or archive the mailbox
- [ ] Delete the AD account
- [ ] Update the inventory sheet

## Rules

- Never share a user's password. Reset it instead.
- Admin accounts are separate from daily accounts and are named, not shared.
- Keep a ticket or note for every request, with who asked and who did it.

# "The Network Is Down": troubleshooting order

Work from the bottom up. Stop at the first thing that fails.

## 0. Scope (1 minute)

- One user, one room, or everyone?
- Internet only, internal only, or both?
- What changed in the last 24 hours (power cut, firewall change, update, new device)?

## 1. Physical

- [ ] Power on the ISP modem/ONT, firewall, core switch? Check lights and UPS
- [ ] Cable seated and link light on at the user's port?
- [ ] Reboot order if needed: modem, firewall, core switch, access switches, access points

## 2. Address

- [ ] The PC has an IP in the right range? (`ipconfig /all`). A 169.254.x.x address means DHCP did not answer
- [ ] Right gateway and DNS server?
- [ ] Two DHCP servers or an address conflict on the VLAN?

## 3. Local network

- [ ] Ping the gateway
- [ ] Ping the file server and printer by IP
- [ ] Check the switch port: up/down, errors, speed/duplex, VLAN membership

## 4. Internet

- [ ] Ping a public IP (for example `1.1.1.1`)
- [ ] If it fails, check the firewall WAN status and call the ISP with circuit id and time of failure
- [ ] If a second link exists, confirm failover happened

## 5. Name resolution

- [ ] `nslookup example.com` against the internal DNS, then against a public resolver
- [ ] If only the internal DNS fails, check the DNS service and its forwarders

## 6. Wi-Fi only

- [ ] Access point online in the controller or on the switch port?
- [ ] Channel overlap, too many clients, or a bad firmware version?
- [ ] Wired PC in the same room works? Then the problem is the access point, not the line

## 7. Close the incident

1. Tell the users what was wrong and that it is fixed.
2. Write it down: start, end, cause, fix, who did it.
3. If it can happen again, add a monitor or a preventive step.

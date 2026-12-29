# Office Network Design (reference)

Example for a 10-50 user office with one firewall/router, two switches and a few access points. All addresses are examples from private ranges; replace them.

## 1. Diagram

```
 Internet (ISP 1) ──┐
                    ├── Firewall / Router ── Core switch ──┬── Access switch ── PCs, printers
 Internet (ISP 2) ──┘      (VLAN gateways)                 ├── Server(s)
   (optional backup)                                       └── Access points (Wi-Fi: Staff / Guest)
```

## 2. VLANs and addressing

| VLAN | Purpose | Subnet | Gateway | DHCP range | Notes |
|---|---|---|---|---|---|
| 10 | Servers and network gear | 192.168.10.0/24 | .1 | none (fixed IPs) | Only admins reach this VLAN |
| 20 | Staff PCs and laptops | 192.168.20.0/24 | .1 | .50-.200 | Default for employees |
| 30 | Printers and scanners | 192.168.30.0/24 | .1 | .100-.150 (or fixed) | Staff may print; printers cannot start connections to staff |
| 40 | Guest Wi-Fi | 192.168.40.0/24 | .1 | .50-.200 | Internet only, client isolation on |
| 99 | Management (switches, APs) | 192.168.99.0/24 | .1 | none | Out of reach for users |

Rules of thumb:
- Servers, printers, switches, APs get fixed IPs, listed in the inventory sheet.
- Guests never see internal VLANs. Test it from a guest phone.
- Reserve the first 10 addresses of each subnet for gateway/infra.

## 3. DHCP and DNS

- DHCP gives: gateway, DNS server(s), domain suffix, lease time (8 h for staff, 1 h for guests).
- Internal DNS (Active Directory or a small Linux server) answers internal names and forwards the rest to two public resolvers.
- Use DHCP reservations (by MAC) for devices that must keep an address but are not configured manually.
- Do not run two DHCP servers on one VLAN. Check with a rogue-DHCP test after any change.

## 4. Wi-Fi

| SSID | VLAN | Security | Notes |
|---|---|---|---|
| Office-Staff | 20 | WPA2/WPA3 with per-user or strong shared key | Hidden SSID adds nothing; skip it |
| Office-Guest | 40 | WPA2/WPA3 + client isolation | Rotate the key every few months |

- Place access points by measuring signal, not by guessing. Use non-overlapping channels (1/6/11 in 2.4 GHz) and prefer 5 GHz.
- Repeaters are the last resort; wire the access points whenever possible.

## 5. Remote access and port forwarding

- Prefer a VPN to the firewall over opening ports for desktops.
- If a port must be forwarded (for example, a single service), restrict it by source IP, use a non-default port when the service allows it, and log it in the change log.
- Never expose RDP or databases directly to the internet.
- A remote-support tool (such as AnyDesk) is acceptable for helpdesk when access is confirmed by the user at each session.

## 6. ISP failover

- A second link (even a cheaper one) saves a business day. Configure failover by health check (ping a stable public address), not by link state alone.
- Keep the ISP support numbers, contract id and circuit id in the documentation sheet.

## 7. Documentation to keep

1. This diagram and the VLAN table.
2. A sheet with every fixed IP, MAC, location and owner.
3. Firewall rules in plain language ("Staff may reach the file server on SMB").
4. A change log: date, who, what, why, how to roll back.
5. Credentials in a password manager, never in this repository.

## 8. Acceptance test after any network change

- [ ] A staff PC gets the right IP and can browse
- [ ] A staff PC reaches the file server and the printer
- [ ] A guest phone reaches the internet and nothing internal
- [ ] Name resolution works for internal and external names
- [ ] No second DHCP server answers
- [ ] The change log was updated


# Micro-05: Zero-Trust (iptables) – Least-Privilege Baseline

Deny-all by default; allow only what you need.

## Quick start
```bash
cp .env.example .env
# edit ALLOWED_SSH_CIDR, SSH_PORT, toggles
sudo ./apply.sh
# rollback if needed:
sudo ./rollback.sh
```
**Warning:** جرّب في لاب وافتح Console/SSH ثانية قبل التطبيق.

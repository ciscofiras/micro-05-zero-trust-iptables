
#!/usr/bin/env bash
set -euo pipefail
[ -f .env ] && source .env || source .env.example

ipt() { sudo iptables "$@"; }

echo "[*] Apply Zero-Trust (IPv4)"
ipt -F; ipt -X; ipt -t nat -F; ipt -t nat -X; ipt -t mangle -F; ipt -t mangle -X
ipt -P INPUT DROP; ipt -P FORWARD DROP; ipt -P OUTPUT DROP

ipt -A INPUT -i lo -j ACCEPT
ipt -A OUTPUT -o lo -j ACCEPT
ipt -A INPUT  -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ipt -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

ipt -A INPUT -p tcp --dport "${SSH_PORT}" -s "${ALLOWED_SSH_CIDR}" -m conntrack --ctstate NEW -j ACCEPT

[ "${ALLOW_ICMP_IN:-0}" = "1" ] && ipt -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

[ "${ALLOW_EGRESS_DNS:-0}" = "1" ] && {
  ipt -A OUTPUT -p udp --dport 53 -m conntrack --ctstate NEW -j ACCEPT
  ipt -A OUTPUT -p tcp --dport 53 -m conntrack --ctstate NEW -j ACCEPT
}

[ "${ALLOW_EGRESS_WEB:-0}" = "1" ] && {
  ipt -A OUTPUT -p tcp --dport 80  -m conntrack --ctstate NEW -j ACCEPT
  ipt -A OUTPUT -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT
}

sudo iptables-save > rules.v4.example
sudo iptables -S

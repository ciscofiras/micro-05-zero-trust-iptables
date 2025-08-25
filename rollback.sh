
#!/usr/bin/env bash
set -euo pipefail
ipt() { sudo iptables "$@"; }
ipt -F; ipt -X; ipt -t nat -F; ipt -t nat -X; ipt -t mangle -F; ipt -t mangle -X
ipt -P INPUT ACCEPT; ipt -P FORWARD ACCEPT; ipt -P OUTPUT ACCEPT
sudo iptables -S

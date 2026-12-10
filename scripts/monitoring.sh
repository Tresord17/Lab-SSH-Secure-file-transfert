#!/usr/bin/env bash
# Monitoring and verification on the SSH server

# Follow SSH logs live (logins, failures, sessions)
sudo journalctl -u ssh -f

# Review the last 10 minutes (useful after a brute-force attempt)
sudo journalctl -u ssh --since "10 minutes ago"

# Active SSH connections
sudo ss -tnp | grep sshd

# Host key fingerprint, to compare with the one shown to the client
ssh-keygen -l -f /etc/ssh/ssh_host_ed25519_key.pub

# File integrity after transfer
sha256sum /home/margo/rapport.txt

# Network capture: in Wireshark, use the display filter  tcp.port == 22

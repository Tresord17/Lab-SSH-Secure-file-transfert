#!/usr/bin/env bash
# OpenSSH server setup on Kali Linux (lab server: 10.4.40.96)
# Run step by step: some commands open an editor or ask for a password.

# 1. Install and start OpenSSH Server
sudo apt update
sudo apt install openssh-server -y
sudo systemctl enable --now ssh
sudo systemctl status ssh
sudo ss -tlnp | grep :22

# 2. Allow SSH through the firewall
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# 3. Back up the configuration before editing it
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo nano /etc/ssh/sshd_config          # Banner, SFTP subsystem, auth settings

# 4. Warning banner shown at login
echo "Authorized access only" | sudo tee /etc/ssh/banner.txt
sudo systemctl restart ssh

# 5. Dedicated account used for remote transfers
sudo useradd -m -s /bin/bash margo
sudo passwd margo

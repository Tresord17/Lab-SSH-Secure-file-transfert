# SSH Secure File Transfer & Intrusion Detection Lab

**English** | [Français](README.fr.md)

Hands-on lab on securing file transfers with SSH: deploying an OpenSSH server, transferring files with SCP and SFTP, verifying integrity, monitoring the service, detecting a brute-force attempt and hardening the configuration.

Carried out at **ENSPY (National Advanced School of Engineering, University of Yaoundé I)**, Cybersecurity and Digital Investigation program, course *Security of Communication Protocols* (2026-2027).

> All tests were run on my own virtual machines, on an isolated lab network. The password shown in the brute-force step belongs to a throwaway test account.

## Scenario

A university stores confidential administrative documents on a central server. The network administrator must send and retrieve files from a Windows workstation while guaranteeing confidentiality and integrity, and must be able to detect server impersonation (MITM) or brute-force attempts.

## Lab environment

| Machine | IP address | Role |
|---|---|---|
| Admin workstation (Windows, PowerShell 7) | 10.4.40.164 | SSH / SCP / SFTP client |
| SSH server (Kali Linux, VMware) | 10.4.40.96 | OpenSSH server, account `margo` |
| Attacker (Kali Linux, VMware) | 10.4.40.214 | Controlled brute-force test |

![Lab architecture](screenshots/00-lab-architecture.png)

## What I did

### 1. Server setup
Installed OpenSSH Server, enabled the service, opened port 22, backed up `sshd_config`, added a login banner and created a dedicated user.

![SSH service active](screenshots/03-ssh-service-active.png)

### 2. Secure transfers (SCP and SFTP)
Checked the host key fingerprint on first connection, then uploaded, downloaded and recursively copied files with SCP, and managed files interactively with SFTP.

![First connection and host key](screenshots/12-first-connection-host-key.png)
![SFTP session](screenshots/16-sftp-session.png)

### 3. Integrity check
Compared SHA-256 hashes on both sides (`sha256sum` on Linux, `Get-FileHash` on Windows): identical values, the file was not altered.

![SHA-256 on Windows](screenshots/18-sha256-windows.png)

### 4. Monitoring
Followed logins live with `journalctl`, listed active sessions with `ss`, and captured port 22 traffic with Wireshark: the payload is encrypted and unreadable.

![Encrypted SSH payload](screenshots/21-encrypted-payload.png)

### 5. Server identity
Compared the Ed25519 host key fingerprint displayed on the server with the one shown to the client: they match, which rules out server impersonation.

### 6. Brute-force detection
Ran a controlled dictionary attack against the test account. A large wordlist was blocked by the server; a short list of common passwords found the weak test password. Every attempt is visible in the server logs.

![Brute-force attempts in the logs](screenshots/24-brute-force-in-logs.png)

### 7. Hardening
Switched to Ed25519 key-based authentication (with passphrase), lowered `MaxAuthTries` to 4 and disabled password authentication.

![Hardened sshd_config](screenshots/26-hardened-sshd-config.png)

## Key takeaways

- SSH guarantees confidentiality and integrity, as the Wireshark capture and the SHA-256 comparison show.
- Checking the host key fingerprint is the simple defence against server impersonation.
- Encryption does not protect a weak password: key-based authentication plus `PasswordAuthentication no` closes that door.
- Logs make brute-force attempts easy to spot; Fail2ban would block them automatically.

## Repository content

| Path | Content |
|---|---|
| `report/SSH_Lab_Report_FR.pdf` | Full lab report (French, 16 pages) |
| `scripts/server-setup.sh` | Server installation and configuration |
| `scripts/client-transfers.ps1` | SCP, SFTP, integrity check and key setup from Windows |
| `scripts/monitoring.sh` | Logs, sessions and fingerprint checks |
| `config/sshd_config.hardening` | Directives changed in `sshd_config` |
| `screenshots/` | All 27 lab screenshots (MAC address and disk serial masked) |

## Tools

OpenSSH, SCP, SFTP, PowerShell 7, Kali Linux, VMware, Wireshark, journalctl, ss, Hydra (controlled test only).

## Author

**Brunel Trésor DSAMAGO JAFFO** - Cybersecurity and Digital Investigation engineering student, ENSPY.

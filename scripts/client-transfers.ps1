# Secure file transfers from the Windows admin workstation (PowerShell 7)
# Server: margo@10.4.40.96

# 1. First connection: check the host key fingerprint before typing "yes"
ssh margo@10.4.40.96

# 2. Upload and download with SCP
"Document confidentiel de l'universite" | Out-File -Encoding utf8 rapport.txt
scp rapport.txt margo@10.4.40.96:/home/margo/
scp margo@10.4.40.96:/home/margo/rapport.txt ./rapport_recu.txt

# 3. Recursive transfer of a folder
mkdir documents_secret
scp -r .\documents_secret\ margo@10.4.40.96:/home/margo/

# 4. Interactive session with SFTP (ls, lls, get, put, cd, rm)
sftp margo@10.4.40.96

# 5. Integrity check: compare with `sha256sum` on the server
Get-FileHash .\rapport_recu.txt -Algorithm SHA256

# 6. Key-based authentication (Ed25519, protected by a passphrase)
ssh-keygen -t ed25519 -C "margo@windows"
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh margo@10.4.40.96 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"
ssh margo@10.4.40.96

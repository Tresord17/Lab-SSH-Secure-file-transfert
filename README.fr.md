# Laboratoire SSH : transferts sécurisés et détection d'intrusion

[English](README.md) | **Français**

TP pratique sur la sécurisation des transferts de fichiers avec SSH : déploiement d'un serveur OpenSSH, transferts SCP et SFTP, vérification de l'intégrité, surveillance du service, détection d'une attaque par force brute et durcissement de la configuration.

Réalisé à l'**ENSPY (École Nationale Supérieure Polytechnique de Yaoundé, Université de Yaoundé I)**, filière Cybersécurité et Investigation Numérique, UE *Sécurité des Protocoles de Communication* (2026-2027).

> Tous les tests ont été menés sur mes propres machines virtuelles, dans un réseau de laboratoire isolé. Le mot de passe visible lors de la force brute est celui d'un compte de test jetable.

## Scénario

Une université conserve des documents administratifs confidentiels sur un serveur central. L'administrateur réseau doit y envoyer et en récupérer des fichiers depuis un poste Windows en garantissant leur confidentialité et leur intégrité, et doit pouvoir détecter une usurpation du serveur (MITM) ou une attaque par force brute.

## Environnement

| Machine | Adresse IP | Rôle |
|---|---|---|
| Poste administrateur (Windows, PowerShell 7) | 10.4.40.164 | Client SSH / SCP / SFTP |
| Serveur SSH (Kali Linux, VMware) | 10.4.40.96 | Serveur OpenSSH, compte `margo` |
| Poste attaquant (Kali Linux, VMware) | 10.4.40.214 | Test de force brute contrôlé |

![Architecture du laboratoire](screenshots/00-lab-architecture.png)

## Ce que nous avons réalisé

### 1. Mise en place du serveur
Installation d'OpenSSH Server, activation du service, ouverture du port 22, sauvegarde de `sshd_config`, bannière de connexion et création d'un compte dédié.

![Service SSH actif](screenshots/03-ssh-service-active.png)

### 2. Transferts sécurisés (SCP et SFTP)
Vérification de l'empreinte de la clé d'hôte à la première connexion, puis envoi, récupération et copie récursive avec SCP, et gestion interactive des fichiers avec SFTP.

![Première connexion et clé d'hôte](screenshots/12-first-connection-host-key.png)
![Session SFTP](screenshots/16-sftp-session.png)

### 3. Vérification de l'intégrité
Comparaison des empreintes SHA-256 des deux côtés (`sha256sum` sous Linux, `Get-FileHash` sous Windows) : valeurs identiques, le fichier n'a pas été altéré.

![SHA-256 côté Windows](screenshots/18-sha256-windows.png)

### 4. Surveillance
Suivi des connexions en direct avec `journalctl`, sessions actives avec `ss` et capture du trafic du port 22 avec Wireshark : le contenu est chiffré et illisible.

![Contenu SSH chiffré](screenshots/21-encrypted-payload.png)

### 5. Identité du serveur
L'empreinte Ed25519 affichée sur le serveur correspond à celle présentée au client, ce qui écarte une usurpation du serveur.

### 6. Détection de la force brute
Attaque par dictionnaire contrôlée contre le compte de test. Un grand dictionnaire est bloqué par le serveur ; une courte liste de mots de passe courants retrouve le mot de passe faible. Chaque tentative apparaît dans les journaux.

![Tentatives visibles dans les journaux](screenshots/24-brute-force-in-logs.png)

### 7. Durcissement
Passage à l'authentification par clé Ed25519 (avec phrase de passe), `MaxAuthTries` réduit à 4 et authentification par mot de passe désactivée.

![sshd_config durci](screenshots/26-hardened-sshd-config.png)

## À retenir

- SSH garantit la confidentialité et l'intégrité, comme le montrent Wireshark et la comparaison SHA-256.
- Vérifier l'empreinte de la clé d'hôte est la parade simple contre l'usurpation du serveur.
- Le chiffrement ne protège pas un mot de passe faible : l'authentification par clé et `PasswordAuthentication no` ferment cette porte.
- Les journaux révèlent facilement la force brute ; Fail2ban permettrait de la bloquer automatiquement.

## Contenu du dépôt

| Chemin | Contenu |
|---|---|
| `report/SSH_Lab_Report_FR.pdf` | Rapport complet du TP (16 pages) |
| `scripts/server-setup.sh` | Installation et configuration du serveur |
| `scripts/client-transfers.ps1` | SCP, SFTP, intégrité et clés depuis Windows |
| `scripts/monitoring.sh` | Journaux, sessions et empreintes |
| `config/sshd_config.hardening` | Directives modifiées dans `sshd_config` |
| `screenshots/` | Les 27 captures du TP |

## Outils

OpenSSH, SCP, SFTP, PowerShell 7, Kali Linux, VMware, Wireshark, journalctl, ss, Hydra (test contrôlé uniquement).

## Auteur

**Brunel Trésor DSAMAGO JAFFO** - Étudiant ingénieur en Cybersécurité et Investigation Numérique, ENSPY.

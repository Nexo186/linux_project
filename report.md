# TechNova Solutions - Linux Project Report

**Course:** Linux – Second Level, Information Technology Department  
**Instructor:** Dr. Eman Shawky  
**University:** Borg El Arab Technological University  
**Project:** Linux Company Environment Setup and Administration  
**Team:** TechNova Solutions IT Department  
**Date:** 2026-11-27  

---

## 1. Introduction

This report describes the practical implementation of a Linux-based company
environment for **TechNova Solutions**, a newly established company that uses
Ubuntu Linux to manage its employees, departments, files, and system resources.

The environment was implemented on Ubuntu Linux (recommended via VirtualBox)
and includes:

- User accounts for company employees
- Departmental groups (IT, HR, Finance, Marketing)
- A directory structure representing the company's departments
- Role-based file permissions using `chmod`, `chown`, and `chgrp`
- File searching with `find` and `grep`
- Compressed backups of company files using `tar`
- System monitoring (users, processes, disk space, resources)

A Bash automation script (`setup_technova.sh`) was also developed to automate
the entire setup (bonus task, +5 marks).

---

## 2. Users and Groups

### 2.1 Groups Created (Departments)

| Group | Department |
|-------|------------|
| `dept_it` | IT |
| `dept_hr` | HR |
| `dept_finance` | Finance |
| `dept_marketing` | Marketing |

Command used: `sudo groupadd dept_<department>`

### 2.2 User Accounts Created

| User | Department | Group |
|------|------------|-------|
| alice | IT | dept_it |
| bob | IT | dept_it |
| carol | HR | dept_hr |
| dave | Finance | dept_finance |
| eve | Finance | dept_finance |
| frank | Marketing | dept_marketing |
| grace | Marketing | dept_marketing |

Command used:
```
sudo useradd -m -s /bin/bash -G dept_<dept> <user>
echo "<user>:<password>" | sudo chpasswd
```

Verification: `id <user>` confirms group membership.

---

## 3. Directory and File Structure

Created under `/opt/technova`:

```
/opt/technova/
├── IT/
│   ├── network_config.txt
│   └── server_inventory.txt
├── HR/
│   └── employee_records.txt      (confidential)
├── Finance/
│   └── budget_2026.txt           (confidential)
├── Marketing/
│   └── campaign_plan.txt
├── shared/
│   └── company_policy.txt        (readable by all)
└── backups/
```

Key commands: `mkdir -p`, `cat > file <<'EOF'`, `touch`, `cp`, `mv`, `rm`.

---

## 4. Permissions and Access Control

Permissions were configured according to employee roles:

| Path | Owner | Group | Permissions | Meaning |
|------|-------|-------|-------------|---------|
| /opt/technova/IT | root | dept_it | 770 (rwxrwx---) | IT group only |
| /opt/technova/HR | root | dept_hr | 770 (rwxrwx---) | HR group only |
| /opt/technova/Finance | root | dept_finance | 770 (rwxrwx---) | Finance group only |
| /opt/technova/Marketing | root | dept_marketing | 770 (rwxrwx---) | Marketing group only |
| /opt/technova/shared | root | users | 775 (rwxrwxr-x) | All employees |
| Confidential files (*.txt in HR/Finance) | root | dept_* | 640 (rw-r-----) | Group read only |
| shared/company_policy.txt | root | users | 644 (rw-r--r--) | Readable by all |

Commands used: `chmod`, `chown`, `chgrp`.

**Access tests performed:**
- `alice` (IT) can read `/opt/technova/IT/network_config.txt` ✅
- `alice` (IT) **cannot** read `/opt/technova/HR/employee_records.txt` ❌ (Permission denied)
- `carol` (HR) can read HR files ✅
- All employees can read `/opt/technova/shared/company_policy.txt` ✅

---

## 5. File Searching and Backup

### 5.1 Searching
- Locate files by name: `find /opt/technova -name "*.txt"`
- Find a misplaced file anywhere: `sudo find / -name "budget_2026.txt"`
- Search text within files: `grep -r "CONFIDENTIAL" /opt/technova`

### 5.2 Backups
- Full company backup:
  `sudo tar -czf /var/backups/technova/technova_backup_<date>.tar.gz -C /opt/technova IT HR Finance Marketing shared`
- Finance department backup (practical challenge):
  `sudo tar -czf /var/backups/technova/finance_backup_<date>.tar.gz -C /opt/technova Finance`

Automated compressed backups (`.tar.gz`) are stored under `/var/backups/technova/` (and `/opt/technova/backups/` is reserved as a root-only directory for manual backups).

---

## 6. System Monitoring

The following commands were used to inspect system resources:

| Command | What it shows |
|---------|---------------|
| `uname -a`, `hostnamectl` | Kernel and OS information |
| `who`, `w` | Logged-in users |
| `ps aux`, `top` | Running processes |
| `df -h` | Disk space by filesystem |
| `du -sh /opt/technova/*` | Disk usage per directory |
| `free -h` | Memory usage |
| `uptime` | System load and uptime |

To identify space-consuming directories:
```
sudo du -sh /opt/technova/* | sort -rh | head -n 10
```

---

## 7. Bash Automation Script (Bonus, +5 marks)

The file `setup_technova.sh` automates the complete environment setup:

1. Creates departmental groups (`dept_it`, `dept_hr`, `dept_finance`, `dept_marketing`)
2. Creates employee user accounts and assigns them to the correct groups
3. Creates the directory structure under `/opt/technova`
4. Creates essential company files in each department
5. Configures permissions with `chmod`, `chown`, and `chgrp`
6. Creates compressed backups (`tar.gz`) of company files, including a dedicated Finance backup
7. Prints a verification summary and logs all actions to `/var/log/technova_setup_<timestamp>.log`

**How to run:**
```
chmod +x setup_technova.sh
sudo ./setup_technova.sh
```

The script is idempotent (re-running it will not duplicate users/groups) and
includes error handling (`set -euo pipefail`).

---

## 8. Practical Challenges – Solutions Implemented

| Challenge | Solution |
|-----------|----------|
| New employee account + correct permissions | `useradd ... -G dept_finance` + `chmod 640` + `chown root:dept_finance` |
| Prevent unauthorized access to confidential files | Department folders `770`, files `640`, group-owned by the department |
| Locate a misplaced file and restore it | `sudo find / -name "<file>"`, then `mv` to the correct directory |
| Backup Finance Department files | `tar -czf ... Finance` |
| Identify large directories | `du -sh ... \| sort -rh` |

---

## 9. Conclusion

The TechNova Solutions Linux environment was successfully configured and tested.
All project requirements (A–E) were implemented, access controls were verified
using different employee accounts, backups were created and tested, and system
resources were monitored. The Bash automation script provides a reproducible,
one-command setup for the entire environment.

**Total possible marks: 25 (20 main + 5 bonus for the automation script).**

---

### Files Submitted

| File | Description |
|------|-------------|
| `setup_technova.sh` | Bonus Bash automation script |
| `commands.md` | Command reference with purposes |
| `report.md` | This report |
| (screenshots) | Screenshots of implementation and testing |

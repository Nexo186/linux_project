# TechNova Solutions - Linux Commands Reference

**Course:** Linux – Second Level, Information Technology Department  
**Instructor:** Dr. Eman Shawky  
**University:** Borg El Arab Technological University  
**Project:** Linux Company Environment Setup and Administration  

This document lists the Linux commands used to set up and administer the
TechNova company environment, grouped by project requirement section, with an
explanation of each command's purpose.

> ⚠️  Run all administrative commands as root (prefix with `sudo` or run from a
> root shell) unless stated otherwise.

---

## A. User and Group Management

| Command | Purpose | Example |
|---------|---------|---------|
| `groupadd` | Create a new group representing a department. | `sudo groupadd dept_it` |
| `useradd -m -s /bin/bash -G <group> <user>` | Create a user account with a home directory and assign to a group. | `sudo useradd -m -s /bin/bash -G dept_it alice` |
| `usermod -aG <group> <user>` | Add an existing user to an additional group (append, do not remove others). | `sudo usermod -aG dept_hr carol` |
| `passwd <user>` or `echo "user:pass" \| chpasswd` | Set/change a user's password. | `echo "alice:TechNova2026!" \| sudo chpasswd` |
| `id <user>` | Display user and group IDs and group memberships. | `id alice` |
| `getent group <group>` | Look up a group in the system databases (e.g. /etc/group). | `getent group dept_finance` |
| `cat /etc/passwd` / `cat /etc/group` | View local user and group account definitions. | `cat /etc/passwd` |
| `deluser <user>` / `groupdel <group>` | Remove a user account or group (cleanup). | `sudo deluser alice` |

**Files modified:** `/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/gshadow`, `/home/<user>/`

---

## B. File and Directory Management

| Command | Purpose | Example |
|---------|---------|---------|
| `mkdir -p <path>` | Create a directory and any missing parent directories. | `sudo mkdir -p /opt/technova/IT` |
| `touch <file>` | Create an empty file (or update its timestamp). | `touch /opt/technova/shared/notes.txt` |
| `cat > <file>` / `<<'EOF' ... EOF` | Create a file with content (here-document). | `cat > file.txt <<'EOF' ... EOF` |
| `cp <src> <dst>` | Copy files or directories. | `cp /opt/technova/IT/a.txt /opt/technova/IT/a_backup.txt` |
| `mv <src> <dst>` | Move or rename files/directories. | `mv old.txt new.txt` |
| `rm <file>` / `rm -r <dir>` | Delete files or directories. | `rm /opt/technova/HR/tmp.txt` |
| `ls` / `ls -la` | List directory contents (with details, hidden files, permissions). | `ls -la /opt/technova` |
| `pwd` | Print the current working directory. | `pwd` |
| `cd <path>` | Change directory. | `cd /opt/technova/Finance` |
| `cat <file>` / `less` / `head` / `tail` | View file contents. | `cat /opt/technova/IT/server_inventory.txt` |

---

## C. Permissions and Access Control

| Command | Purpose | Example |
|---------|---------|---------|
| `chmod <mode> <file>` | Change file/directory permissions (numeric or symbolic). | `chmod 770 /opt/technova/IT` |
| `chown <owner>:<group> <file>` | Change file/directory owner and group. | `chown root:dept_it /opt/technova/IT` |
| `chgrp <group> <file>` | Change only the group ownership. | `chgrp dept_hr /opt/technova/HR/policy.txt` |
| `umask` | Show/set the default creation mask for new files. | `umask 027` |
| `ls -la` | Verify resulting permissions and ownership. | `ls -la /opt/technova` |

**Permission numeric reference:**
- `7` = rwx (read+write+execute), `6` = rw-, `5` = r-x, `4` = r--, `0` = ---
- `770` = owner rwx, group rwx, others none (department folders)
- `775` = owner rwx, group rwx, others r-x (shared folder)
- `640` = owner rw-, group r--, others none (confidential files)
- `644` = owner rw-, group r--, others r-- (public company policy)

**Access rule applied in this project:**
- Department folder `dept_X`: only members of `dept_X` can enter/read/write.
- `shared/`: readable by all employees.
- Confidential HR/Finance files: `640`, group-only.

---

## D. File Searching and Backup

| Command | Purpose | Example |
|---------|---------|---------|
| `find <path> <options>` | Search for files/directories by name, type, size, date, etc. | `find /opt/technova -name "*.txt"` |
| `find / -name <file>` | Search the whole filesystem for a misplaced file. | `sudo find / -name "budget_2026.txt"` |
| `grep <pattern> <file>` | Search for text within a file. | `grep "CONFIDENTIAL" /opt/technova/HR/*.txt` |
| `grep -r <pattern> <path>` | Recursively search text in all files under a directory. | `grep -r "budget" /opt/technova` |
| `tar -czf <archive>.tar.gz <path>` | Create a compressed (gzip) archive backup. | `tar -czf backup.tar.gz -C /opt/technova IT HR` |
| `tar -tzf <archive>.tar.gz` | List contents of a compressed archive without extracting. | `tar -tzf backup.tar.gz` |
| `tar -xzf <archive>.tar.gz` | Extract a compressed archive. | `tar -xzf backup.tar.gz` |
| `gzip <file>` / `gunzip <file>.gz` | Compress/decompress a single file. | `gzip notes.txt` |

---

## E. System Monitoring

| Command | Purpose | Example |
|---------|---------|---------|
| `uname -a` | Display kernel/system information. | `uname -a` |
| `hostnamectl` | Show hostname and OS details. | `hostnamectl` |
| `who` / `w` | Show logged-in users. | `who` |
| `last` | Show recent logins. | `last` |
| `ps aux` / `top` / `htop` | Monitor running processes. | `ps aux` |
| `df -h` | Check disk space usage (human-readable). | `df -h` |
| `du -sh <dir>` / `du -ah <dir>` | Check directory/file disk usage. | `du -sh /opt/technova` |
| `free -h` | Show memory usage. | `free -h` |
| `uptime` | Show system uptime and load average. | `uptime` |
| `lscpu` | Show CPU information. | `lscpu` |

---

## Practical Challenges – Command Examples

| Scenario | Command(s) |
|----------|------------|
| New employee account + correct permissions | `sudo useradd -m -s /bin/bash -G dept_finance newuser; echo 'newuser:Pass123!' \| sudo chpasswd` |
| Prevent unauthorized access to confidential files | `sudo chmod 640 /opt/technova/Finance/*; sudo chown root:dept_finance /opt/technova/Finance/*` |
| Locate a misplaced file and restore it | `sudo find / -name "misplaced.txt"; sudo mv /tmp/misplaced.txt /opt/technova/HR/` |
| Backup the Finance Department's files | `sudo tar -czf /var/backups/technova/finance_backup.tar.gz -C /opt/technova Finance` |
| Identify directories consuming significant disk space | `sudo du -sh /opt/technova/* \| sort -rh \| head -n 10` |

---

## Deliverables Checklist

- [ ] Configured Ubuntu Linux environment (users, groups, directories, permissions)
- [ ] Commands document (`commands.md`) — this file
- [ ] Bash automation script (`setup_technova.sh`) — bonus (+5 marks)
- [ ] Screenshots of implementation and testing
- [ ] Brief report (`report.md`) describing completed tasks and results

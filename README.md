# TechNova Solutions - Linux Course Project

**Course:** Linux (Second Level) – Information Technology Department  
**Instructor:** Dr. Eman Shawky  
**University:** Borg El Arab Technological University  

## Project
Set up and administer a Linux company environment for **TechNova Solutions** on
Ubuntu Linux. Includes users/groups, directories, permissions, file search,
backups, system monitoring, plus a bonus Bash automation script.

## Files in this folder

| File | Purpose |
|------|---------|
| `setup_technova.sh` | Bonus Bash script that automates the whole setup (users, groups, dirs, permissions, backups) |
| `commands.md` | Reference of every Linux command used, grouped by project requirement, with explanations |
| `report.md` | Brief report describing completed tasks and results |
| `criteria.pdf` | Original project criteria |
| `criteria_extracted.txt` | Plain-text extraction of criteria.pdf |

## How to run (on Ubuntu Linux)

1. Copy this folder into your Ubuntu VM (e.g. via shared folder, USB, or Git).
2. Open a terminal in the folder.
3. Make the script executable and run it as root:

```bash
chmod +x setup_technova.sh
sudo ./setup_technova.sh
```

4. The script will:
   - Create groups: `dept_it`, `dept_hr`, `dept_finance`, `dept_marketing`
   - Create users: alice, bob (IT); carol (HR); dave, eve (Finance); frank, grace (Marketing)
   - Create `/opt/technova/{IT,HR,Finance,Marketing,shared,backups}`
   - Create company files in each department
   - Set permissions (770 dept folders, 640 confidential files, 775 shared)
   - Create compressed backups under `/var/backups/technova/`
   - Log everything to `/var/log/technova_setup_<timestamp>.log`

5. Test permissions by switching to an employee account:

```bash
su - alice
cat /opt/technova/IT/network_config.txt     # OK
cat /opt/technova/HR/employee_records.txt   # Permission denied (expected)
exit
```

## Requirements covered

- **A.** User and Group Management
- **B.** File and Directory Management
- **C.** Permissions and Access Control (chmod/chown/chgrp)
- **D.** File Searching and Backup (find/grep/tar)
- **E.** System Monitoring
- **Bonus.** Bash Automation Script (+5 marks)

## Notes

- All administrative commands require root (`sudo`).
- Do not modify critical system files unnecessarily (per project notes).
- Each team member should be able to explain and execute the commands independently
  (AI usage policy: understand what you submit).

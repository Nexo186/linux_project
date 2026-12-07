# TechNova Solutions – Linux Company Setup

## Project Overview

This project automates the basic setup and administration of a Linux company environment using a Bash script.

The scenario is based on **TechNova Solutions**, a fictional company with four departments: IT, HR, Finance, and Marketing.

The script automates user and group creation, department directory setup, file creation, permissions management, and backup creation.

## Requirements

- Ubuntu Linux
- A terminal
- Administrator privileges (`sudo`)
- Bash shell

## Departments and Employees

| Department | Employee Username |
|---|---|
| IT | `ahmed_it` |
| HR | `sara_hr` |
| Finance | `omar_finance` |
| Marketing | `nour_marketing` |

Each department has a corresponding Linux group.

## Features

- **User Management:** Creates employee accounts for the four departments.
- **Group Management:** Creates department groups and assigns employees to their respective groups.
- **Directory Management:** Creates a company directory with separate department folders.
- **File Management:** Generates an information file for each department.
- **Permissions Management:** Applies directory and file permissions to control access.
- **Backup Management:** Creates a Finance department backup using `tar`.

## Installation and Execution

### 1. Download the project

Clone the repository or download the project files from GitHub.

### 2. Open the terminal

Navigate to the directory containing `LINUX_project.sh`.

### 3. Run the script

```bash
sudo bash LINUX_project.sh
```

The script requires administrator privileges because it creates system users, groups, and directories.

### 4. Set employee passwords

After the script finishes, configure passwords for the employee accounts:

```bash
sudo passwd ahmed_it
sudo passwd sara_hr
sudo passwd omar_finance
sudo passwd nour_marketing
```

## Directory Structure

The script creates the following structure:

```text
/company/
├── IT/
│   └── IT_Info.txt
├── HR/
│   └── HR_Info.txt
├── Finance/
│   └── Finance_Info.txt
├── Marketing/
│   └── Marketing_Info.txt
└── Backups/
    └── Finance_Backup.tar
```

## Permissions

The project uses Linux ownership and permission commands to control access.

| Resource | Permission | Purpose |
|---|---|---|
| Department directories | `770` | Owner and group have full access |
| Department information files | `660` | Owner and group can read and write |
| Backup directory | `700` | Restricted to its owner |

## Troubleshooting

### `$'\r': command not found`

This error can occur when the script is saved with Windows-style line endings (`CRLF`).

To convert the file to Linux-style line endings (`LF`), run:

```bash
sed -i 's/\r$//' LINUX_project.sh
```

Then execute the script again:

```bash
sudo bash LINUX_project.sh
```

Alternatively, change the line-ending format to `LF` in VS Code before saving.

## Technologies and Commands

- Bash scripting
- Linux user and group management
- Linux file and directory management
- Linux permissions and ownership
- `mkdir`, `touch`, `echo`, `ls`
- `useradd`, `groupadd`, `passwd`
- `chmod`, `chown`, `chgrp`
- `grep`, `tar`

## Project Purpose

This project demonstrates practical Linux system administration concepts through a simulated company environment. It combines the commands and techniques covered in the Linux course into one automated setup process.

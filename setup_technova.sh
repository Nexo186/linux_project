#!/bin/bash
#
# =============================================================================
# TechNova Solutions - Linux Company Environment Setup Script
# Course: Linux (Borg El Arab Technological University - IT Department)
# Instructor: Dr. Eman Shawky
#
# This BONUS script automates the setup of the TechNova company environment:
#   1. Creates groups representing departments (IT, HR, Finance, Marketing)
#   2. Creates user accounts for employees and assigns them to groups
#   3. Creates the departmental directory structure under /opt/technova
#   4. Creates essential company files in the appropriate directories
#   5. Configures access permissions using chmod, chown, and chgrp
#   6. Creates compressed backups of company files
#
# Run as root (sudo). Tested on Ubuntu Linux.
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
BASE_DIR="/opt/technova"
BACKUP_DIR="/var/backups/technova"
DATE_STAMP="$(date +%Y%m%d_%H%M%S)"
LOG_FILE="/var/log/technova_setup_${DATE_STAMP}.log"

# Departments and their corresponding groups
DEPARTMENTS="IT HR Finance Marketing"

# Employees: "username:department"
# IT department
USERS="
alice:IT
bob:IT
# HR department
carol:HR
# Finance department
dave:Finance
eve:Finance
# Marketing department
frank:Marketing
grace:Marketing
"

# -----------------------------------------------------------------------------
# Logging helper
# -----------------------------------------------------------------------------
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# -----------------------------------------------------------------------------
# Preconditions
# -----------------------------------------------------------------------------
if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: This script must be run as root (use sudo)." >&2
    exit 1
fi

if ! command -v useradd >/dev/null 2>&1; then
    echo "ERROR: 'useradd' not found. Install the 'passwd' package." >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1

log "============================================================"
log " TechNova Solutions environment setup started"
log " Base directory: $BASE_DIR"
log "============================================================"

# -----------------------------------------------------------------------------
# Step 1: Create departmental groups
# -----------------------------------------------------------------------------
log "Step 1: Creating departmental groups..."
for dept in $DEPARTMENTS; do
    group_name="dept_${dept,,}"   # lowercase: dept_it, dept_hr, ...
    if getent group "$group_name" >/dev/null 2>&1; then
        log "  Group '$group_name' already exists - skipping."
    else
        groupadd "$group_name"
        log "  Created group '$group_name'."
    fi
done

# -----------------------------------------------------------------------------
# Step 2: Create user accounts and assign them to department groups
# -----------------------------------------------------------------------------
log "Step 2: Creating employee user accounts..."
while IFS=: read -r user dept; do
    # Skip blank lines and comments
    [[ -z "$user" || "$user" =~ ^[[:space:]]*# ]] && continue

    group_name="dept_${dept,,}"

    if id "$user" >/dev/null 2>&1; then
        log "  User '$user' already exists - ensuring group membership."
    else
        useradd -m -s /bin/bash -G "users,$group_name" "$user"
        echo "${user}:TechNova2026!" | chpasswd
        log "  Created user '$user' (groups: users, $group_name)."
    fi

    # Ensure the user is a member of 'users' and their department group (idempotent)
    for req_group in users "$group_name"; do
        if ! id -nG "$user" | tr ' ' '\n' | grep -qx "$req_group"; then
            usermod -aG "$req_group" "$user"
            log "  Added '$user' to group '$req_group'."
        fi
    done
done <<< "$USERS"

# -----------------------------------------------------------------------------
# Step 3: Create directory structure for departments
# -----------------------------------------------------------------------------
log "Step 3: Creating departmental directory structure..."
mkdir -p "$BASE_DIR"/{IT,HR,Finance,Marketing,shared,backups}
log "  Created base directories under $BASE_DIR."

# -----------------------------------------------------------------------------
# Step 4: Create essential company files
# -----------------------------------------------------------------------------
log "Step 4: Creating essential company files..."

# IT department files
cat > "$BASE_DIR/IT/network_config.txt" <<'EOF'
TechNova IT - Network Configuration
-----------------------------------
Main gateway: 192.168.1.1
DNS servers: 8.8.8.8, 1.1.1.1
VPN subnet: 10.0.0.0/24
EOF

cat > "$BASE_DIR/IT/server_inventory.txt" <<'EOF'
TechNova IT - Server Inventory
------------------------------
SRV-01: File server (Ubuntu 22.04 LTS)
SRV-02: Web server (Nginx)
SRV-03: Database server (PostgreSQL)
EOF

# HR department files
cat > "$BASE_DIR/HR/employee_records.txt" <<'EOF'
TechNova HR - Employee Records (CONFIDENTIAL)
---------------------------------------------
1. Alice Johnson - IT Manager
2. Bob Smith - IT Support Specialist
3. Carol Davis - HR Manager
4. David Wilson - Finance Manager
5. Evelyn Brown - Accountant
6. Frank Miller - Marketing Manager
7. Grace Lee - Marketing Coordinator
EOF

# Finance department files
cat > "$BASE_DIR/Finance/budget_2026.txt" <<'EOF'
TechNova Finance - Budget 2026 (CONFIDENTIAL)
---------------------------------------------
IT Department:     $120,000
HR Department:     $ 45,000
Finance Department:$ 30,000
Marketing Dept.:   $ 55,000
Total:             $250,000
EOF

# Marketing department files
cat > "$BASE_DIR/Marketing/campaign_plan.txt" <<'EOF'
TechNova Marketing - Q1 2026 Campaign Plan
-------------------------------------------
Campaign: TechNova Launch
Target audience: SMEs in the MENA region
Budget: $55,000
Channels: LinkedIn, Google Ads, Email
EOF

# Shared company file (readable by all employees)
cat > "$BASE_DIR/shared/company_policy.txt" <<'EOF'
TechNova Solutions - Company Policy
-----------------------------------
1. All employees must comply with the IT security policy.
2. Confidential departmental files must not be shared outside the department.
3. Report any security incidents to the IT department immediately.
4. Work hours: 09:00 - 17:00, Sunday through Thursday.
EOF

log "  Essential company files created."

# -----------------------------------------------------------------------------
# Step 5: Configure access permissions
# -----------------------------------------------------------------------------
log "Step 5: Configuring access permissions (chmod / chown / chgrp)..."

# Department directories: owner root, group = department, rwxrwx--- (770)
chown root:dept_it     "$BASE_DIR/IT"
chown root:dept_hr     "$BASE_DIR/HR"
chown root:dept_finance "$BASE_DIR/Finance"
chown root:dept_marketing "$BASE_DIR/Marketing"
chmod 770 "$BASE_DIR/IT" "$BASE_DIR/HR" "$BASE_DIR/Finance" "$BASE_DIR/Marketing"

# Shared directory: owner root, group users, rwxrwxr-x (775)
chown root "$BASE_DIR/shared"
chgrp users "$BASE_DIR/shared"
chmod 775 "$BASE_DIR/shared"

# Backups directory: root only
chown root:root "$BASE_DIR/backups"
chmod 700 "$BASE_DIR/backups"

# File-level permissions
# IT files: readable by IT group only
chown root:dept_it "$BASE_DIR/IT"/*
chmod 640 "$BASE_DIR/IT"/*

# HR files: confidential - HR group only, no access for others
chown root:dept_hr "$BASE_DIR/HR"/*
chmod 640 "$BASE_DIR/HR"/*

# Finance files: confidential - Finance group only
chown root:dept_finance "$BASE_DIR/Finance"/*
chmod 640 "$BASE_DIR/Finance"/*

# Marketing files: Marketing group only
chown root:dept_marketing "$BASE_DIR/Marketing"/*
chmod 640 "$BASE_DIR/Marketing"/*

# Shared company policy: readable by all
chown root:users "$BASE_DIR/shared/company_policy.txt"
chmod 644 "$BASE_DIR/shared/company_policy.txt"

log "  Permissions configured."

# -----------------------------------------------------------------------------
# Step 6: Create compressed backups of company files
# -----------------------------------------------------------------------------
log "Step 6: Creating compressed backups..."
BACKUP_ARCHIVE="$BACKUP_DIR/technova_backup_${DATE_STAMP}.tar.gz"
tar -czf "$BACKUP_ARCHIVE" -C "$BASE_DIR" IT HR Finance Marketing shared
log "  Backup created: $BACKUP_ARCHIVE"

# Also keep a dated copy of just the Finance department (per practical challenge)
FINANCE_BACKUP="$BACKUP_DIR/finance_backup_${DATE_STAMP}.tar.gz"
tar -czf "$FINANCE_BACKUP" -C "$BASE_DIR" Finance
log "  Finance department backup created: $FINANCE_BACKUP"

# -----------------------------------------------------------------------------
# Step 7: Verification summary
# -----------------------------------------------------------------------------
log "============================================================"
log " Setup complete. Verification summary:"
log "------------------------------------------------------------"
log "Groups:"
getent group dept_it dept_hr dept_finance dept_marketing | while IFS=: read -r name _ _ members; do
    log "  - $name (members: $members)"
done

log "Users and their groups:"
for u in alice bob carol dave eve frank grace; do
    if id "$u" >/dev/null 2>&1; then
        log "  - $u: $(id "$u")"
    fi
done

log "Directory structure and permissions under $BASE_DIR:"
ls -la "$BASE_DIR"
echo
ls -la "$BASE_DIR/IT" "$BASE_DIR/HR" "$BASE_DIR/Finance" "$BASE_DIR/Marketing" "$BASE_DIR/shared"

log "Backups:"
ls -lh "$BACKUP_DIR"

log "============================================================"
log " TechNova Solutions environment setup finished successfully."
log " Log file: $LOG_FILE"
log "============================================================"

echo
echo "NOTE: Test permissions by switching to an employee account, e.g.:"
echo "  su - alice"
echo "  cat /opt/technova/HR/employee_records.txt   (should be denied)"
echo "  cat /opt/technova/IT/network_config.txt     (should succeed)"
echo "  exit"

exit 0

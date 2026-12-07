
#!/bin/bash

echo "================================"
echo " TechNova Solutions Setup"
echo "================================"

# Check if the script is running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script using sudo."
    exit 1
fi

# Create department groups
echo "Creating department groups..."

for group in IT HR Finance Marketing
do
    if grep -q "^$group:" /etc/group; then
        echo "$group group already exists."
    else
        groupadd "$group"
        echo "$group group created."
    fi
done

# Create employee accounts
echo "Creating employee accounts..."

if grep -q "^ahmed_it:" /etc/passwd; then
    echo "Ahmed account already exists."
else
    useradd -m -s /bin/bash -g IT ahmed_it
fi

if grep -q "^sara_hr:" /etc/passwd; then
    echo "Sara account already exists."
else
    useradd -m -s /bin/bash -g HR sara_hr
fi

if grep -q "^omar_finance:" /etc/passwd; then
    echo "Omar account already exists."
else
    useradd -m -s /bin/bash -g Finance omar_finance
fi

if grep -q "^nour_marketing:" /etc/passwd; then
    echo "Nour account already exists."
else
    useradd -m -s /bin/bash -g Marketing nour_marketing
fi

# Create company directories
echo "Creating company directories..."

if [ ! -d /company ]; then
    mkdir /company
fi

for department in IT HR Finance Marketing
do
    mkdir -p "/company/$department"
done

# Create department files
echo "Creating department files..."

echo "IT Department Information" > /company/IT/IT_Info.txt
echo "HR Department Information" > /company/HR/HR_Info.txt
echo "Finance Department Information" > /company/Finance/Finance_Info.txt
echo "Marketing Department Information" > /company/Marketing/Marketing_Info.txt

# Set directory ownership and permissions
echo "Setting permissions..."

for department in IT HR Finance Marketing
do
    chown root "/company/$department"
    chgrp "$department" "/company/$department"
    chmod 770 "/company/$department"
    chmod 660 "/company/$department"/*.txt
done

# Create backup directory
echo "Creating backup directory..."

if [ ! -d /company/Backups ]; then
    mkdir /company/Backups
fi

# Create Finance department backup
echo "Creating Finance backup..."

tar -cvf /company/Backups/Finance_Backup.tar /company/Finance

chmod 700 /company/Backups

# Display completion message
echo "================================"
echo " TechNova Setup Completed!"
echo "================================"

echo "Company directories:"
ls /company

echo "Backup created successfully."

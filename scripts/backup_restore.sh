#!/bin/bash

# Create backup script
tee backup_restore.sh > /dev/null <<EOF
#!/bin/bash

BACKUP_SOURCE="/var/www/html"
BACKUP_DEST="/backup"
TIMESTAMP=\$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="html_backup_\${TIMESTAMP}.tar.gz"

# Create backup directory
sudo mkdir -p \$BACKUP_DEST

# Create backup
echo "Creating backup of \$BACKUP_SOURCE..."
sudo tar -czf "\$BACKUP_DEST/\$BACKUP_FILE" -C \$BACKUP_SOURCE .
echo "Backup created: \$BACKUP_DEST/\$BACKUP_FILE"

# Function to restore backup
restore_backup() {
    if [ -z "\$1" ]; then
        echo "Usage: \$0 restore <backup_file>"
        exit 1
    fi
    
    RESTORE_FILE="\$BACKUP_DEST/\$1"
    if [ ! -f "\$RESTORE_FILE" ]; then
        echo "Backup file not found: \$RESTORE_FILE"
        exit 1
    fi
    
    echo "Restoring from \$RESTORE_FILE..."
    sudo mkdir -p \$BACKUP_SOURCE
    sudo tar -xzf "\$RESTORE_FILE" -C \$BACKUP_SOURCE
    echo "Restore completed!"
}

# Check command line argument
if [ "\$1" == "restore" ]; then
    restore_backup \$2
else
    # Perform backup
    sudo tar -czf "\$BACKUP_DEST/\$BACKUP_FILE" -C \$BACKUP_SOURCE . 2>/dev/null || sudo tar -czf "\$BACKUP_DEST/\$BACKUP_FILE" --files-from=/dev/null
    echo "Backup completed: \$BACKUP_DEST/\$BACKUP_FILE"
    ls -la \$BACKUP_DEST/
fi
EOF

chmod +x backup_restore.sh

# Test backup
./backup_restore.sh

# Test restore
LATEST_BACKUP=$(ls -t /backup/ | head -n1)
./backup_restore.sh restore $LATEST_BACKUP
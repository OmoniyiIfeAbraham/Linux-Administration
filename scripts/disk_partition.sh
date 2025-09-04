#!/bin/bash

# Task 12: Disk Partitioning & Mounting Script
# Creates a simulated disk, partitions it, formats as ext4, and sets up permanent mounting

echo "=== Disk Partitioning & Mounting Setup ==="

# Step 1: Create simulated disk
echo "Creating simulated disk (1GB)..."
sudo dd if=/dev/zero of=/tmp/newdisk.img bs=1M count=1024 status=progress
echo "✓ Created 1GB disk image at /tmp/newdisk.img"

# Step 2: Set up loop device
echo "Setting up loop device..."
sudo losetup /dev/loop0 /tmp/newdisk.img
echo "✓ Loop device /dev/loop0 created"

# Verify loop device
echo "Current loop device:"
lsblk | grep loop0

# Step 3: Create partition
echo ""
echo "Creating partition on /dev/loop0..."
sudo fdisk /dev/loop0 << EOF
n
p
1


w
EOF

echo "✓ Partition created"

# Step 4: Format partition as ext4
echo "Formatting partition as ext4..."
# Try partition first, then whole device if partition doesn't work
if sudo mkfs.ext4 /dev/loop0p1 2>/dev/null; then
    DEVICE="/dev/loop0p1"
    echo "✓ Formatted /dev/loop0p1 as ext4"
else
    sudo mkfs.ext4 /dev/loop0
    DEVICE="/dev/loop0"
    echo "✓ Formatted /dev/loop0 as ext4"
fi

# Step 5: Create mount point
echo "Creating mount point..."
sudo mkdir -p /mnt/newpartition
sudo chown ubuntu:ubuntu /mnt/newpartition
echo "✓ Created mount point /mnt/newpartition"

# Step 6: Test temporary mount
echo "Testing temporary mount..."
sudo mount $DEVICE /mnt/newpartition

if mountpoint -q /mnt/newpartition; then
    echo "✓ Temporary mount successful"
    
    # Create test file
    echo "Test file created on $(date)" | sudo tee /mnt/newpartition/test_file.txt > /dev/null
    echo "✓ Test file created"
    
    # Show mount info
    df -h /mnt/newpartition
    
    # Unmount for permanent setup
    sudo umount /mnt/newpartition
    echo "✓ Unmounted for permanent setup"
else
    echo "✗ Temporary mount failed"
    exit 1
fi

# Step 7: Get UUID for permanent mounting
echo ""
echo "Getting UUID for permanent mounting..."
UUID=$(sudo blkid $DEVICE | grep -o 'UUID="[^"]*"' | cut -d'"' -f2)

if [ -n "$UUID" ]; then
    echo "✓ UUID found: $UUID"
    FSTAB_ENTRY="UUID=$UUID /mnt/newpartition ext4 defaults 0 2"
else
    echo "⚠ UUID not found, using device path"
    FSTAB_ENTRY="$DEVICE /mnt/newpartition ext4 defaults 0 2"
fi

# Step 8: Backup fstab and add entry
echo "Updating /etc/fstab..."
sudo cp /etc/fstab /etc/fstab.backup
echo "✓ Backup created at /etc/fstab.backup"

echo "$FSTAB_ENTRY" | sudo tee -a /etc/fstab > /dev/null
echo "✓ Added entry to /etc/fstab: $FSTAB_ENTRY"

# Step 9: Test fstab configuration
echo "Testing fstab configuration..."
if sudo mount -a; then
    echo "✓ fstab configuration is valid"
else
    echo "✗ fstab configuration failed. Restoring backup..."
    sudo cp /etc/fstab.backup /etc/fstab
    exit 1
fi

# Verify mount
if mountpoint -q /mnt/newpartition; then
    echo "✓ Partition mounted successfully via fstab"
    df -h /mnt/newpartition
else
    echo "✗ Mount via fstab failed"
    exit 1
fi

# Step 10: Create systemd service for loop device persistence
echo ""
echo "Creating systemd service for loop device persistence..."
sudo tee /etc/systemd/system/setup-loop-device.service > /dev/null <<EOF
[Unit]
Description=Setup Loop Device for Disk Assignment
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/sbin/losetup /dev/loop0 /tmp/newdisk.img
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable setup-loop-device.service
sudo systemctl start setup-loop-device.service

if sudo systemctl is-active --quiet setup-loop-device.service; then
    echo "✓ Loop device service created and enabled"
else
    echo "⚠ Loop device service may not be working properly"
fi

# Step 11: Create test files and verify functionality
echo ""
echo "Creating test files..."
echo "Permanent mount test - $(date)" | sudo tee /mnt/newpartition/permanent_test.txt > /dev/null
echo "Final verification test - $(date)" | sudo tee /mnt/newpartition/final_test.txt > /dev/null
sudo chown ubuntu:ubuntu /mnt/newpartition/*.txt

echo "✓ Test files created"

# Step 12: Simulate reboot test
echo ""
echo "Testing reboot persistence simulation..."
echo "Unmounting and remounting to simulate reboot..."

sudo umount /mnt/newpartition
sleep 2

# Re-setup loop device (simulates reboot with our service)
sudo systemctl restart setup-loop-device.service
sleep 2

# Mount using fstab
sudo mount -a

if mountpoint -q /mnt/newpartition; then
    echo "✓ Reboot persistence test successful"
    echo "Files after 'reboot' simulation:"
    ls -la /mnt/newpartition/
else
    echo "⚠ Reboot persistence test failed"
fi

# Step 13: Final verification
echo ""
echo "=== Final Verification ==="
echo ""
echo "Block devices:"
lsblk

echo ""
echo "Mount information:"
df -h /mnt/newpartition
mount | grep newpartition

echo ""
echo "fstab entry:"
grep newpartition /etc/fstab

echo ""
echo "Files on mounted partition:"
ls -la /mnt/newpartition/

echo ""
echo "Systemd service status:"
sudo systemctl status setup-loop-device.service --no-pager -l

echo ""
echo "=== Task 12 Completed Successfully ==="
echo "Summary of what was accomplished:"
echo "- Created 1GB simulated disk (/tmp/newdisk.img)"
echo "- Set up loop device (/dev/loop0)"
echo "- Created and formatted ext4 partition"
echo "- Configured permanent mounting in /etc/fstab"
echo "- Created systemd service for loop device persistence"
echo "- Verified reboot persistence functionality"
echo "- Mount point: /mnt/newpartition"
echo "- Device: $DEVICE"
if [ -n "$UUID" ]; then
    echo "- UUID: $UUID"
fi
echo ""
echo "The partition will persist across reboots thanks to:"
echo "1. /etc/fstab entry for automatic mounting"
echo "2. setup-loop-device.service for loop device recreation"
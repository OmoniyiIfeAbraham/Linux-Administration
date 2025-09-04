#!/bin/bash

# Task 10: SSH Key Authentication + Hardening Script
# Run this script on my VM after copying my public key

echo "=== SSH Hardening and Key Authentication Setup ==="
echo "WARNING: Keep my current SSH session open as backup!"
echo "Press Ctrl+C to cancel, or Enter to continue..."
read

# Step 1: Backup current SSH configuration
echo "Backing up current SSH configuration..."
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
echo "✓ Backup created at /etc/ssh/sshd_config.backup"

# Step 2: Create hardened SSH configuration
echo "Creating hardened SSH configuration..."
sudo tee /etc/ssh/sshd_config > /dev/null <<'EOF'
# SSH Hardened Configuration - Task 10
# Port and Protocol
Port 22
Protocol 2

# Host Keys
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# Logging
SyslogFacility AUTH
LogLevel INFO

# Authentication Settings
LoginGraceTime 60
PermitRootLogin no
StrictModes yes
MaxAuthTries 3
MaxSessions 4

# Public Key Authentication
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Password Authentication - DISABLED
PasswordAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no

# Kerberos and GSSAPI
KerberosAuthentication no
GSSAPIAuthentication no

# Forwarding
X11Forwarding no
AllowTcpForwarding no
GatewayPorts no

# Session settings
ClientAliveInterval 300
ClientAliveCountMax 0

# Network settings
AddressFamily inet
ListenAddress 0.0.0.0

# Subsystem
Subsystem sftp /usr/lib/openssh/sftp-server
EOF

echo "✓ Hardened SSH configuration created"

# Step 3: Test SSH configuration
echo "Testing SSH configuration syntax..."
if sudo sshd -t; then
    echo "✓ SSH configuration syntax is valid"
else
    echo "✗ SSH configuration has errors. Restoring backup..."
    sudo cp /etc/ssh/sshd_config.backup /etc/ssh/sshd_config
    echo "Backup restored. Please check the configuration manually."
    exit 1
fi

# Step 4: Show current SSH directory setup
echo "Current SSH directory setup:"
ls -la ~/.ssh/
echo ""

# Step 5: Ensure authorized_keys has correct permissions
if [ -f ~/.ssh/authorized_keys ]; then
    chmod 600 ~/.ssh/authorized_keys
    echo "✓ Set authorized_keys permissions to 600"
else
    echo "⚠ Warning: ~/.ssh/authorized_keys not found"
    echo "Make sure you've copied your public key to the server"
    echo "Run: ssh-copy-id -i ~/.ssh/your_key.pub ubuntu@server_ip"
fi

# Step 6: Restart SSH service
echo ""
echo "IMPORTANT: This will restart the SSH service."
echo "Make sure you have your SSH key properly set up!"
echo "Press Enter to restart SSH, or Ctrl+C to cancel..."
read

sudo systemctl restart sshd

if sudo systemctl is-active --quiet sshd; then
    echo "✓ SSH service restarted successfully"
else
    echo "✗ SSH service failed to restart. Restoring backup..."
    sudo cp /etc/ssh/sshd_config.backup /etc/ssh/sshd_config
    sudo systemctl restart sshd
    echo "Backup restored and SSH service restarted"
    exit 1
fi

# Step 7: Verify SSH hardening settings
echo ""
echo "=== SSH Hardening Verification ==="
echo "Current SSH settings:"
sudo sshd -T | grep -E "passwordauthentication|permitrootlogin|pubkeyauthentication"

echo ""
echo "SSH service status:"
sudo systemctl status sshd --no-pager -l

echo ""
echo "=== Task 10 Completed Successfully ==="
echo "SSH has been hardened with the following security measures:"
echo "- Password authentication disabled"
echo "- Root login disabled"  
echo "- Key-based authentication enabled"
echo "- Connection limits configured"
echo "- Forwarding disabled"
echo ""
echo "IMPORTANT: Test your SSH connection from a new terminal before closing this session!"
echo "If you can't connect, the backup is available at /etc/ssh/sshd_config.backup"
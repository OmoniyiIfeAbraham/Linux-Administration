# Linux Administration Assignment

## Student Information
- **Name:** Ife Abraham Omoniyi
- **Course:** Linux Administration
- **Instructor:** Abdullahi Jafar Musa, MSc
- **Email for Review:** sheikjafar32@gmail.com
- **Date:** 04/09/2025

## Assignment Overview
Complete implementation of 15 Linux administration tasks with automation scripts, configuration files, and comprehensive documentation.

## Environment Setup
- **Platform:** AWS EC2 Instance
- **OS:** Ubuntu 22.04 LTS
- **Instance Type:** t3.micro
- **Connection:** SSH with key-based authentication

## Tasks Completed

### ✅ Task 1: User & Group Management Automation
**Script:** `scripts/user_management.sh`
- Created 5 users (dev1-dev5)
- Added users to 'devteam' group
- Set temporary passwords with forced change on first login
- **Commands used:**
  ```bash
  sudo groupadd devteam
  sudo useradd -m -s /bin/bash username
  sudo usermod -a -G devteam username
  echo "user:password" | sudo chpasswd
  sudo chage -d 0 username
  ```

### ✅ Task 2: File Permissions & ACLs Project
**Script:** `scripts/file_permissions.sh`
**Implementation:** Shared directory with ACL controls
- Created `/shared_data` with group write permissions
- Set sticky bit to prevent file deletion by others
- Granted read-only ACL access to external user
- **Commands used:**
  ```bash
  sudo mkdir /shared_data
  sudo chown :devteam /shared_data
  sudo chmod 2770 /shared_data
  sudo setfacl -m u:testuser:r-x /shared_data
  ```

### ✅ Task 3: Apache Virtual Hosts Setup
**Script:** `scripts/apache_virtual.sh`
**Configuration:** Two virtual hosts with separate logs
- Configured site1.local and site2.local
- Separate document roots: `/var/www/site1.local`, `/var/www/site2.local`
- Individual error and access logs
- **Files:** `configs/site1.local.conf`, `configs/site2.local.conf`

### ✅ Task 4: SSL/TLS Implementation
**Script:** `scripts/ssl_tls.sh`
**Implementation:** Self-signed SSL certificate
- Generated SSL certificate using openssl
- Enabled HTTPS for site1.local
- **Commands used:**
  ```bash
  sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/site1.local.key \
    -out /etc/ssl/certs/site1.local.crt
  ```

### ✅ Task 5: MySQL Remote Access & Security
**Script:** `scripts/mysql_remote.sh`
**Configuration:** Secure remote database access
- Configured MySQL for remote connections
- Created database 'testdb' with limited-privilege user
- Enabled secure remote access
- **Commands used:**
  ```bash
  CREATE DATABASE testdb;
  CREATE USER 'remote_user'@'%' IDENTIFIED BY 'SecurePass123!';
  GRANT SELECT, INSERT, UPDATE, DELETE ON testdb.* TO 'remote_user'@'%';
  ```

### ✅ Task 6: Firewall Configuration
**Script:** `scripts/firewall_config.sh`
**Tool:** UFW (Uncomplicated Firewall)
- Configured default deny policy
- Allowed HTTP (80), HTTPS (443), SSH (22), MySQL (3306)
- Restricted access to specific IP ranges
- **Commands used:**
  ```bash
  sudo ufw default deny incoming
  sudo ufw allow 80,443/tcp
  sudo ufw allow from 10.0.0.0/24 to any port 22,3306
  ```

### ✅ Task 7: System Monitoring Script
**Script:** `scripts/system_monitor.sh`
- Monitors CPU, Memory, and Disk usage
- Logs to `/var/log/sys_health.log` every 5 minutes
- Configured as cron job
- **Cron entry:** `*/5 * * * * /path/to/system_monitor.sh`

### ✅ Task 8: Log Rotation Setup
**Script:** `scripts/log_rotation.sh`
**Configuration:** Custom application log rotation
- Daily rotation with compression
- Retains 7 days of logs
- **File:** `/etc/logrotate.d/myapp`

### ✅ Task 9: DNS Server Setup
**Script:** `scripts/dns_server.sh`
**Service:** BIND9 DNS Server
- Configured local caching DNS server
- Created custom zone for 'myuniversity.local'
- **Zone file:** `configs/db.myuniversity.local`

### ✅ Task 10: SSH Key Authentication + Hardening
**Script:** `scripts/ssh_hardening.sh`
**Security:** Enhanced SSH configuration
- Disabled password authentication
- Disabled root login
- Enabled key-based authentication only
- **File:** Modified `/etc/ssh/sshd_config`

### ✅ Task 11: Systemd Service Creation
**Script:** `scripts/systemd_service.sh`
**Service:** Custom systemd service
- Created hello-service that runs at boot
- **Files:** 
  - Service script: `/usr/local/bin/hello-service.sh`
  - Service file: `/etc/systemd/system/hello-service.service`

### ✅ Task 12: Disk Partitioning & Mounting
**Script:** `scripts/disk_partition.sh`
**Implementation:** Persistent disk mounting
- Created new partition and formatted as ext4
- Configured permanent mounting via `/etc/fstab`
- Tested reboot persistence

### ✅ Task 13: Postfix Mail Server (Local Only)
**Script:** `scripts/postfix_mail.sh`
**Service:** Local mail delivery
- Configured Postfix for local-only delivery
- Tested mail delivery between users
- **Configuration:** Modified `/etc/postfix/main.cf`

### ✅ Task 14: Backup & Restore Project
**Script:** `scripts/backup_restore.sh`
- Automated backup of `/var/www/html`
- Timestamped backups to `/backup/`
- Restore functionality with verification

### ✅ Task 15: Containerization Challenge (8 Marks)
**Script:** `scripts/containerization.sh`
**Platform:** Docker
- Installed Docker/containerization platform
- Deployed Nginx container on port 8080
- Verified service accessibility
- **Commands used:**
  ```bash
  docker run -d --name nginx-container -p 8080:80 nginx:latest
  curl http://localhost:8080
  ```

## File Structure
```
Linux Admin Assignment/
├── scripts/
│   ├── user_management.sh
│   ├── system_monitor.sh
│   ├── backup_restore.sh
│   └── verify_tasks.sh
├── screenshots/
│   ├── task1_execution.png
│   ├── task2_execution.png
│   ├── task3_execution.png
│   ├── task6_execution.png
│   ├── task9_execution.png
│   ├── task15_execution.png
│   └── [other screenshots]
└── README.md
```

## Installation and Usage

### Prerequisites
- AWS EC2 Ubuntu instance
- SSH access with key-based authentication
- Sudo privileges

### Quick Start
```bash

# Make scripts executable
chmod +x scripts/*.sh

# Run individual tasks
./scripts/user_management.sh
./scripts/system_monitor.sh
./scripts/backup_restore.sh
```

## Screenshots Documentation

All task executions have been documented with screenshots showing:
- Command execution and output
- Configuration file contents
- Service status verification
- Error handling and troubleshooting

Screenshots are organized by task number and stored in the `screenshots/` directory.

## Conclusion

All 15 tasks have been successfully completed with working implementations, proper documentation, and execution.

---
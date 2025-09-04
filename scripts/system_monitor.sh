#!/bin/bash

# Create system monitoring script
tee system_monitor.sh > /dev/null <<EOF
#!/bin/bash

LOG_FILE="/var/log/sys_health.log"
TIMESTAMP=\$(date '+%Y-%m-%d %H:%M:%S')

# Create log file if it doesn't exist
sudo touch \$LOG_FILE

# Get system stats
CPU_USAGE=\$(top -bn1 | grep "Cpu(s)" | awk '{print \$2}' | awk -F'%' '{print \$1}')
MEM_USAGE=\$(free | grep Mem | awk '{printf "%.1f", \$3/\$2 * 100.0}')
DISK_USAGE=\$(df -h / | awk 'NR==2{print \$5}' | sed 's/%//')

# Log the information
echo "[\$TIMESTAMP] CPU: \${CPU_USAGE}% | Memory: \${MEM_USAGE}% | Disk: \${DISK_USAGE}%" | sudo tee -a \$LOG_FILE

EOF

chmod +x system_monitor.sh

# Add to crontab (run every 5 minutes)
(crontab -l 2>/dev/null; echo "*/5 * * * * $(pwd)/system_monitor.sh") | crontab -

# Test the script
./system_monitor.sh
sudo tail /var/log/sys_health.log
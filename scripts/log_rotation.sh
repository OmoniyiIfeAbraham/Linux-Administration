# Create a sample application log
sudo mkdir -p /var/log/myapp
sudo touch /var/log/myapp/app.log
echo "Sample log entry $(date)" | sudo tee -a /var/log/myapp/app.log

# Create logrotate configuration
sudo tee /etc/logrotate.d/myapp > /dev/null <<EOF
/var/log/myapp/app.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 644 root root
}
EOF

# Test logrotate configuration
sudo logrotate -d /etc/logrotate.d/myapp

# Force rotation for testing
sudo logrotate -f /etc/logrotate.d/myapp
ls -la /var/log/myapp/
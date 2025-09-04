# Install Postfix and mailutils
sudo apt install postfix mailutils -y

# Configure Postfix (select "Local only" during installation)
sudo dpkg-reconfigure postfix

# Update main configuration
sudo tee -a /etc/postfix/main.cf > /dev/null <<EOF
# Local delivery only
inet_interfaces = loopback-only
mydestination = \$myhostname, localhost.\$mydomain, localhost
EOF

# Restart Postfix
sudo systemctl restart postfix

# Send test email
echo "This is a test email body" | mail -s "Test Email" dev1

# Check mail for dev1
sudo -u dev1 mail

# Check mail logs
sudo tail /var/log/mail.log
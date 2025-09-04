# Install Apache
sudo apt install apache2 -y
sudo systemctl enable apache2

# Create document roots
sudo mkdir -p /var/www/site1.local
sudo mkdir -p /var/www/site2.local

# Create sample index files
echo "<h1>Welcome to Site1.local</h1>" | sudo tee /var/www/site1.local/index.html
echo "<h1>Welcome to Site2.local</h1>" | sudo tee /var/www/site2.local/index.html

# Create virtual host configurations
sudo tee /etc/apache2/sites-available/site1.local.conf > /dev/null <<EOF
<VirtualHost *:80>
    ServerName site1.local
    DocumentRoot /var/www/site1.local
    ErrorLog \${APACHE_LOG_DIR}/site1_error.log
    CustomLog \${APACHE_LOG_DIR}/site1_access.log combined
</VirtualHost>
EOF

sudo tee /etc/apache2/sites-available/site2.local.conf > /dev/null <<EOF
<VirtualHost *:80>
    ServerName site2.local
    DocumentRoot /var/www/site2.local
    ErrorLog \${APACHE_LOG_DIR}/site2_error.log
    CustomLog \${APACHE_LOG_DIR}/site2_access.log combined
</VirtualHost>
EOF

# Enable sites and disable default
sudo a2ensite site1.local.conf
sudo a2ensite site2.local.conf
sudo a2dissite 000-default.conf

# Restart Apache
sudo systemctl restart apache2

# Add to hosts file for testing
echo "127.0.0.1 site1.local site2.local" | sudo tee -a /etc/hosts

# Test
curl -H "Host: site1.local" http://localhost
curl -H "Host: site2.local" http://localhost
# Enable SSL module
sudo a2enmod ssl

# Create SSL certificate directory
sudo mkdir -p /etc/ssl/private
sudo mkdir -p /etc/ssl/certs

# Generate self-signed certificate for site1.local
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/site1.local.key \
    -out /etc/ssl/certs/site1.local.crt \
    -subj "/C=US/ST=State/L=City/O=Organization/CN=site1.local"

# Create SSL virtual host
sudo tee /etc/apache2/sites-available/site1.local-ssl.conf > /dev/null <<EOF
<VirtualHost *:443>
    ServerName site1.local
    DocumentRoot /var/www/site1.local
    
    SSLEngine on
    SSLCertificateFile /etc/ssl/certs/site1.local.crt
    SSLCertificateKeyFile /etc/ssl/private/site1.local.key
    
    ErrorLog \${APACHE_LOG_DIR}/site1_ssl_error.log
    CustomLog \${APACHE_LOG_DIR}/site1_ssl_access.log combined
</VirtualHost>
EOF

# Enable SSL site
sudo a2ensite site1.local-ssl.conf
sudo systemctl restart apache2

# Test HTTPS
curl -k -H "Host: site1.local" https://localhost
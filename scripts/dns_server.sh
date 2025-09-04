# Install BIND9
sudo apt install bind9 bind9utils bind9-doc -y

# Create zone directory
sudo mkdir -p /etc/bind/zones

# Create forward zone file
sudo tee /etc/bind/zones/db.myuniversity.local > /dev/null <<EOF
\$TTL    604800
@       IN      SOA     ns1.myuniversity.local. admin.myuniversity.local. (
                              1         ; Serial
                         604800         ; Refresh
                          86400         ; Retry
                        2419200         ; Expire
                         604800 )       ; Negative Cache TTL

@       IN      NS      ns1.myuniversity.local.
ns1     IN      A       127.0.0.1
www     IN      A       127.0.0.1
mail    IN      A       127.0.0.1
EOF

# Update named.conf.local
sudo tee -a /etc/bind/named.conf.local > /dev/null <<EOF

zone "myuniversity.local" {
    type master;
    file "/etc/bind/zones/db.myuniversity.local";
};
EOF

# Check configuration
sudo named-checkconf
sudo named-checkzone myuniversity.local /etc/bind/zones/db.myuniversity.local

# Restart BIND9
sudo systemctl restart bind9

# Test DNS resolution
dig @localhost myuniversity.local
nslookup www.myuniversity.local localhost
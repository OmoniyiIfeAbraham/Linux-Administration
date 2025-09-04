# Install and enable UFW
sudo ufw --force enable

# Reset to default policies
sudo ufw --force reset

# Default policies
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Allow SSH (change IP range as needed)
sudo ufw allow from 10.0.0.0/24 to any port 22

# Allow HTTP and HTTPS
sudo ufw allow 80
sudo ufw allow 443

# Allow MySQL from specific IP range
sudo ufw allow from 10.0.0.0/24 to any port 3306

# Enable firewall
sudo ufw --force enable

# Check status
sudo ufw status verbose
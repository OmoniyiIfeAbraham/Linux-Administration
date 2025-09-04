# Install MySQL
sudo apt install mysql-server -y

# Secure MySQL installation
sudo mysql_secure_installation

# Configure MySQL for remote access
sudo sed -i "s/bind-address.*/bind-address = 0.0.0.0/" /etc/mysql/mysql.conf.d/mysqld.cnf

# Restart MySQL
sudo systemctl restart mysql

# Create database and user with least privilege
sudo mysql -e "
CREATE DATABASE IF NOT EXISTS testdb;
CREATE USER IF NOT EXISTS 'remote_user'@'%' IDENTIFIED BY 'SecurePass123!';
GRANT SELECT, INSERT, UPDATE, DELETE ON testdb.* TO 'remote_user'@'%';
FLUSH PRIVILEGES;
"

# Test connection locally
mysql -u remote_user -p -e "SHOW DATABASES;"
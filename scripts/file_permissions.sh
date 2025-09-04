# Install ACL tools
sudo apt install acl -y

# Create shared directory
sudo mkdir -p /shared_data
sudo chown :devteam /shared_data
sudo chmod 2770 /shared_data

# Set sticky bit so users can't delete others' files
sudo chmod +t /shared_data

# Create a test user outside the group
sudo useradd -m testuser

# Set ACL for read-only access to testuser
sudo setfacl -m u:testuser:r-x /shared_data
sudo setfacl -d -m u:testuser:r-x /shared_data

# Verify ACL settings
getfacl /shared_data

# Test the setup
sudo -u dev1 touch /shared_data/dev1_file.txt
sudo -u dev2 touch /shared_data/dev2_file.txt
ls -la /shared_data/

# Verify testuser can read but not write
sudo -u testuser ls /shared_data/
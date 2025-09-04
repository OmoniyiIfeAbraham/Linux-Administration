#!/bin/bash

# Create user management script
echo "Creating user management automation script..."

# Create devteam group
sudo groupadd devteam 2>/dev/null || echo "Group devteam already exists"

# Array of users to create
users=("dev1" "dev2" "dev3" "dev4" "dev5")

for user in "${users[@]}"; do
    # Create user with home directory
    sudo useradd -m -s /bin/bash "$user" 2>/dev/null || echo "User $user already exists"
    
    # Add user to devteam group
    sudo usermod -a -G devteam "$user"
    
    # Set temporary password
    echo "$user:TempPass123!" | sudo chpasswd
    
    # Force password change on first login
    sudo chage -d 0 "$user"
    
    echo "User $user created and added to devteam group"
done

echo "User management completed!"
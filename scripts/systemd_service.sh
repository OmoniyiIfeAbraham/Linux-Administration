# Create a simple script
sudo tee /usr/local/bin/hello-service.sh > /dev/null <<EOF
#!/bin/bash
while true; do
    echo "\$(date): Hello from my custom service!" >> /var/log/hello-service.log
    sleep 60
done
EOF

sudo chmod +x /usr/local/bin/hello-service.sh

# Create systemd service file
sudo tee /etc/systemd/system/hello-service.service > /dev/null <<EOF
[Unit]
Description=Hello World Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/hello-service.sh
Restart=always
User=nobody
Group=nogroup

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable hello-service.service
sudo systemctl start hello-service.service

# Check status
sudo systemctl status hello-service.service
sudo tail /var/log/hello-service.log
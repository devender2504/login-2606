
#!/bin/bash

# Update packages
sudo apt update -y

# Install Git and Nginx
sudo apt install git nginx -y

# Remove old website files
sudo rm -rf /var/www/html/*

# Clone specific branch
cd /tmp
rm -rf login-2606

git clone -b tf --single-branch https://github.com/devender2504/login-2606.git

# Copy files to Nginx directory
sudo cp -r /tmp/login-2606/* /var/www/html/

# Set permissions
sudo chown -R www-data:www-data /var/www/html
sudo chmod -R 755 /var/www/html

# Start Nginx
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "Deployment completed from tf branch!"

# Verify
git -C /tmp/login-2606 branch
curl http://localhost

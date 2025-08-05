#!/bin/bash

# Update system
sudo dnf update -y 

# Check if firewalld is running
sudo systemctl status firewalld

# If it's inactive, start it
sudo systemctl start firewalld
sudo systemctl enable firewalld

# Check current firewall rules
sudo firewall-cmd --list-all 

# Allow HTTP (port 80)
sudo firewall-cmd --permanent --add-service=http
# Allow HTTPS (port 443)
sudo firewall-cmd --permanent --add-service=https
# Reload firewall to apply changes
sudo firewall-cmd --reload

# verify that the services were added
sudo firewall-cmd --list-all

# Install the Nginx web server using the dnf package manager
sudo dnf install nginx -y

# Start and enable Nginx
sudo systemctl start nginx
sudo systemctl enable nginx 

# Verify Nginx status
sudo systemctl status nginx

# Disable the default nginx website
sudo vim /etc/nginx/nginx.conf         # comment out root /usr/share/nginx/html inside this file

 root         /var/www/site1.local;     # Replace with your new root site location 


# Create a new server configuration
 sudo vim /etc/nginx/conf.d/site1.local.conf

 server {
        listen       80;
        listen       [::]:80;
        server_name  site1.local;
        root         /var/www/site1.local;
        index index.html

        location / {
        try_files $uri $uri/ =404;
        }
    }

# Check configuration for syntax errors
sudo nginx -t 

# Create basic website content
sudo mkdir -p /var/www/site1.local

# Create an index.html file in the web content directory
sudo vim index.html

# Change ownership of the website directory
sudo chown -R nginx:nginx /var/www/site1.local
sudo chmod -R +x /var/www

# Set the SELinux security context for the website directory to enable serving web content ( TEMPORARY )
# Lost after Reboot or Relabel
sudo chcon -t httpd_sys_content_t /var/www/site1.local -R
sudo chcon -t httpd_sys_rw_content_t /var/www/site1.local -R

# Set the SELinux security context for the website directory to enable serving web content ( PERMANENT )
sudo semanage fcontext -a -t httpd_sys_content_t "/var/www/site1.local(/.*)?"
sudo restorecon -Rv /var/www/site1.local




# Restart nginx
sudo systemctl restart nginx

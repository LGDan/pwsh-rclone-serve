# Ubuntu base for apache, cgi, powershell, and rclone
FROM --platform=linux/amd64 ubuntu:24.04

RUN apt-get update && \
    apt-get install -y wget && \
    wget -q https://packages.microsoft.com/config/ubuntu/24.04/packages-microsoft-prod.deb && \
    dpkg -i packages-microsoft-prod.deb && \
    rm packages-microsoft-prod.deb && \
    apt-get update && \
    apt-get install -y \
    apt-transport-https \
    software-properties-common \
    apache2 \
    powershell-lts \
    rclone \
    && rm -rf /var/lib/apt/lists/* && \
    a2enmod cgi

# Configure apache to use cgi for powershell scripts and other files
COPY <<EOF /etc/apache2/conf-available/powershell.conf
<Directory /var/www/html>
  Options +ExecCGI
  AddHandler cgi-script .ps1 .sh .csv .json .xml .txt
</Directory>
EOF
RUN a2enconf powershell

# Enable apache directory listing so rclone can parse it
COPY <<EOF /etc/apache2/conf-available/directory.conf
<Directory /var/www/html>
  Options +Indexes
</Directory>
EOF
RUN a2enconf directory

# Only listen on localhost, rclone acts as rev prox
COPY <<EOF /etc/apache2/conf-available/listen.conf
Listen 127.0.0.1:8081
EOF
RUN a2enconf listen

# Create rclone http remote for backend
COPY <<EOF /root/.config/rclone/rclone.conf
[apache]
type = http
url = http://127.0.0.1:8081/scripts
EOF

# Launch script for apache and rclone serve
COPY <<EOF /usr/local/bin/launch.sh
#!/bin/bash
apache2ctl start
rclone serve sftp apache: --addr 0.0.0.0:2022
EOF

RUN chmod +x /usr/local/bin/launch.sh && \
    mkdir -p /var/www/html/scripts

CMD ["/usr/local/bin/launch.sh"]
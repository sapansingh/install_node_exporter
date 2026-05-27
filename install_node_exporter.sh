#!/bin/bash

set -e

VERSION="1.11.1"
USER="node_exporter"

echo "Installing Node Exporter version $VERSION..."

# Create user
id $USER &>/dev/null || useradd --no-create-home --shell /bin/false $USER

# Download
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v$VERSION/node_exporter-$VERSION.linux-amd64.tar.gz

# Extract
tar xvf node_exporter-$VERSION.linux-amd64.tar.gz

# Move binary
cp node_exporter-$VERSION.linux-amd64/node_exporter /usr/local/bin/
chown $USER:$USER /usr/local/bin/node_exporter

# Create systemd service
cat <<EOF > /etc/systemd/system/node_exporter.service
[Unit]
Description=Node Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=$USER
Group=$USER
Type=simple
ExecStart=/usr/local/bin/node_exporter
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd
systemctl daemon-reload

# Enable + start
systemctl enable node_exporter
systemctl start node_exporter

# Check status
systemctl status node_exporter --no-pager

echo "Node Exporter installed successfully!"
echo "Open: http://$(hostname -I | awk '{print $1}'):9100/metrics"
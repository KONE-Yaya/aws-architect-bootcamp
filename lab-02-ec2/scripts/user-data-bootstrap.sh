#!/bin/bash
set -euxo pipefail

mkdir -p /opt/bootcamp

cat > /opt/bootcamp/index.html <<EOF
<!DOCTYPE html>
<html>
  <head><title>AWS Bootcamp</title></head>
  <body>
    <h1>AWS Bootcamp - Lab 02</h1>
    <p>Private EC2 running on Amazon Linux 2023</p>
    <p>Hostname: $(hostname)</p>
  </body>
</html>
EOF

cat > /etc/systemd/system/bootcamp-web.service <<'EOF'
[Unit]
Description=AWS Bootcamp Demo Web Server
After=network.target

[Service]
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0 --directory /opt/bootcamp
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now bootcamp-web
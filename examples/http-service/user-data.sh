#!/bin/bash
set -euo pipefail
install -d /srv/http-example
printf 'ready\n' > /srv/http-example/ready
printf 'Reusable HTTP service example\n' > /srv/http-example/index.html
cat > /etc/systemd/system/http-example.service <<'UNIT'
[Unit]
Description=Simple HTTP service
After=network-online.target
[Service]
WorkingDirectory=/srv/http-example
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0
DynamicUser=true
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now http-example

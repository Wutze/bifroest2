# --------------------------------------------------
# Systemd Firewall Service
# --------------------------------------------------

SERVICE_FILE="/etc/systemd/system/firewall.service"

cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=BiFroest IPv4 Firewall
After=local-fs.target
Before=network-pre.target
Wants=network-pre.target

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/firewall
ExecStart=/opt/firewall/firewall.sh start
ExecStop=/opt/firewall/firewall.sh stop

[Install]
WantedBy=multi-user.target
EOF

# systemd aktualisieren
systemctl daemon-reload

# Firewall Autostart aktivieren
systemctl enable firewall.service

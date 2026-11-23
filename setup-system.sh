# --------------------------------------------------
# Systemd Firewall Service
# --------------------------------------------------

SERVICE_FILE="/etc/systemd/system/firewall.service"
SYSLOG_FILE="/etc/logrotate.d/firewall"
SYSLOGD_FILE="/etc/rsyslog.d/firewall.conf"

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


cat > "$SYSLOG_FILE" <<EOF
## Script nach /etc/logrotate.d/iptables

/var/log/iptables.log {
        monthly
        rotate 12
        compress
        delaycompress
        missingok
        notifempty
        create 644 root root
        postrotate
                /bin/systemctl kill -s HUP rsyslog.service
        endscript
}

EOF

cat > "$SYSLOGD_FILE" <<EOF
###
# BiFroest Firewall logging
# Firewall messages go to /var/log/iptables.log
# and are not written to the normal syslog.

:msg, contains, "[FW]" -/var/log/iptables.log
& stop
EOF

systemctl restart syslog.service

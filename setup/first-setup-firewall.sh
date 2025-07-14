#!/usr/bin/env bash

# =======================================
# Firewall Setup Script
# Erstellt eine neue firewall.conf basierend auf firewall.conf.sample
# =======================================

SAMPLE="firewall.conf.sample"
TARGET="firewall.conf"

echo "### Firewall-Konfigurations-Setup ###"
echo

# Prüfen ob Sample vorhanden
if [ ! -f "$SAMPLE" ]; then
    echo "Fehler: $SAMPLE nicht gefunden!"
    exit 1
fi

# Ziel nicht überschreiben ohne Nachfrage
if [ -f "$TARGET" ]; then
    read -p "$TARGET existiert bereits. Überschreiben? [j/N]: " overwrite
    case "$overwrite" in
        j|J) ;;
        *) echo "Abbruch."; exit 1;;
    esac
fi

# Standardwerte festlegen
DEFAULT_STATUS="DROP"
DEBUG_FW=1

# Externe Schnittstelle automatisch ermitteln
DEFAULT_DEV_EXTERN=$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if ($i=="dev") print $(i+1)}' | head -n1)

# Benutzerdefinierte Eingaben
read -p "Interne Schnittstelle (z. B. ens18): " DEV_INTERN
read -p "Externe Schnittstelle [erkannt: $DEFAULT_DEV_EXTERN]: " DEV_EXTERN
DEV_EXTERN=${DEV_EXTERN:-$DEFAULT_DEV_EXTERN}
read -p "DMZ Schnittstelle (z. B. ens20): " DEV_DMZ1
read -p "LAN1 Schnittstelle (z. B. ens21): " DEV_LAN1
read -p "LAN2 Schnittstelle (optional): " DEV_LAN2
read -p "LAN3 Schnittstelle (optional): " DEV_LAN3

read -p "Internes Netz (z. B. 192.168.104.0/24): " NET_INTERN
read -p "LAN1 Netz (z. B. 10.10.10.0/24): " NET_LAN1
read -p "LAN2 Netz (z. B. 192.168.1.0/24): " NET_LAN2
read -p "LAN3 Netz (optional): " NET_LAN3
read -p "DMZ Netz (z. B. 172.16.16.0/24): " NET_DMZ1
read -p "VPN Netz (z. B. 10.8.0.0/24): " NET_VPN0

read -p "OpenVPN User-IP (z. B. 10.8.0.6): " PRIVATE_VPN1
read -p "DNS1 (z. B. 1.1.1.1): " DNS1
read -p "DNS2 (z. B. 9.9.9.9): " DNS2
read -p "DNS3 (optional): " DNS3
read -p "Interner DNS1 (z. B. 192.168.104.11): " DNS_INTERN1
read -p "Interner DNS2 (optional): " DNS_INTERN2

# Konfiguration schreiben
echo "Erstelle $TARGET ..."

cat > "$TARGET" <<EOF
#!/usr/bin/env bash

# Generiert durch firewall-setup.sh
# $(date)

DEFAULT_STATUS="$DEFAULT_STATUS"
DEBUG_FW=$DEBUG_FW

case \$DEBUG_FW in
    0) LOG_LIMITER="-m limit";;
    1) LOG_LIMITER="";;
esac

DEV_INTERN="$DEV_INTERN"
DEV_EXTERN="$DEV_EXTERN"
DEV_DMZ1="$DEV_DMZ1"
DEV_LAN1="$DEV_LAN1"
DEV_LAN2="$DEV_LAN2"
DEV_LAN3="$DEV_LAN3"

NET_INTERN="$NET_INTERN"
NET_LAN1="$NET_LAN1"
NET_LAN2="$NET_LAN2"
NET_LAN3="$NET_LAN3"

NET_DMZ1="$NET_DMZ1"
NET_VPN0="$NET_VPN0"

PRIVATE_VPN1="$PRIVATE_VPN1"
PRIVATE_VPN2=""
PRIVATE_VPN3=""
PRIVATE_VPN4=""

FW="iptables"

DNS1="$DNS1"
DNS2="$DNS2"
DNS3="$DNS3"

DNS_INTERN1="$DNS_INTERN1"
DNS_INTERN2="$DNS_INTERN2"
EOF

chmod +x "$TARGET"
echo "Konfiguration erfolgreich gespeichert in $TARGET."

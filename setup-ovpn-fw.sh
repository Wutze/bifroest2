#!/usr/bin/env bash
#
# BiFroest Firewall - Installation
# Debian 13
#
# Clone branch ovpn2 for OpenVPN-WebAdmin 2.x.x
#

set -euo pipefail

REPO="https://github.com/Wutze/bifroest2.git"
BRANCH="ovpn2"
INSTALL_DIR="/opt/firewall"

# Farben
GREEN='\033[1;32m'
RED='\033[1;31m'
NC='\033[0m'

info() {
    echo -e "${GREEN}[+]${NC} $1"
}

error() {
    echo -e "${RED}[!]${NC} $1" >&2
    exit 1
}

# Root prüfen
if [[ $EUID -ne 0 ]]; then
    error "Dieses Script muss als root ausgeführt werden."
fi

# Git prüfen
if ! command -v git >/dev/null 2>&1; then
    info "Git ist nicht installiert. Installation wird gestartet."

    apt-get update
    apt-get install -y git
fi

# iptables prüfen
if ! command -v iptables >/dev/null 2>&1; then
    info "iptables ist nicht installiert. Installation wird gestartet."

    apt-get update
    apt-get install -y iptables
fi

# Installationsverzeichnis prüfen
if [[ -e "$INSTALL_DIR" ]]; then
    error "Das Verzeichnis $INSTALL_DIR existiert bereits. Installation abgebrochen."
fi

# Repository klonen
info "Repository wird geklont ..."
git clone --branch "$BRANCH" --single-branch "$REPO" "$INSTALL_DIR"

# Prüfen
if [[ ! -d "$INSTALL_DIR/.git" ]]; then
    error "Git-Repository konnte nicht korrekt angelegt werden."
fi

info "Installation erfolgreich!"
info "Installationsverzeichnis: $INSTALL_DIR"
info "Branch: $BRANCH"

echo
echo "Next Steps:"
echo "  cd $INSTALL_DIR"
echo "  ./setup-system.sh"
echo "for install firewall as systemservice"
echo

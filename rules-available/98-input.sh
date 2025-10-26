#!/usr/bin/env bash
#
# Simple Firewall-Script with iptables
# only IPv4
#
# (c) by Wutze 2006-25 Version 4.0 as bifroest2
#
# This file is copyright under the latest version of the EUPL.
# Please see LICENSE file for your rights under this license.
# Version 1.x
#
# Twitter -> @HuWutze
# Repo: github

# Main-Rules for the Router
# The router is only supposed to transport packets (transport).
# Exceptions may be incoming (input) requests for ping,
# which it may also answer (output).
# Important! The firewall also blocks the communication to itself,
# i.e. localhost, and must therefore also be specified!

# Der Router soll eigentlich nur Pakete transportieren (Transport).
# Ausnahmen sind unter Umständen eingehende (Input) Anfragen
# nach Ping, die er auch beantworten darf (Output).
# Wichtig! Die Firewall blockiert auch die Kommunikation mich sich selbst,
# also localhost und muss demnach ebenfalls angegeben werden!

## Jeder Lokale Host darf mit sich selbst überall hin kommunizieren
$FW -A INPUT -i lo -j ACCEPT
## Auf einen Ping antworten darf das Ding auch
$FW -A INPUT -p icmp --icmp-type 8 -s 0/0 -m state --state NEW,ESTABLISHED,RELATED -j ACCEPT
## Alles was einmal rausgelassen wurde, darf auch zurück antworten
$FW -A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT

# Broadcast DHCP
$FW -A INPUT -i $DEV_INTERN -s 0.0.0.0 -d 255.255.255.255 -p udp -m multiport --dport 67,68 -j ACCEPT

# Auf dem Router läuft ein Webserver, der darf Anfragen annehmen
$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 80 -m state --state NEW -j ACCEPT
$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 443 -m state --state NEW -j ACCEPT

$FW -A INPUT -p tcp -i $DEV_INTERN -m multiport --dport 22,80,443 -j ACCEPT # ssh Dienst, Webserver intern erlauben

## komplette Netzwerke aussperren
BLOCK_NETS=(
"177.154.80.0/22"
"179.189.192.0/21"
"186.195.252.0/22"
"177.154.84.0/22"
)

for NET in "${BLOCK_NETS[@]}"; do
    $FW -A INPUT -s $NET -j DROP
done

## WHITELIST (LAN / DMZ / VPN)
## mit der Konfiguration etwas einfacher, auch wenn das dem Konzept
## mit der firewall.conf widerspricht
for IP in 172.16.16.0/24 10.8.0.0/24 192.168.104.0/24; do
    $FW -A INPUT -s $IP -j ACCEPT
done

## SYN-FLOOD SCHUTZ
$FW -A INPUT -p tcp --syn -m limit --limit 50/second --limit-burst 50 -j RETURN
$FW -A INPUT -p tcp --syn -j DROP

## HTTP / PORT 80
$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 80 \
   -m state --state NEW \
   -m hashlimit \
     --hashlimit-name http \
     --hashlimit 30/second \
     --hashlimit-burst 30 \
     --hashlimit-mode srcip \
   -j ACCEPT

$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 80 \
   -m state --state NEW \
   -m hashlimit --hashlimit-above 30/second \
     --hashlimit-mode srcip --hashlimit-name http \
   -j LOG --log-prefix "[FW] HTTP-flood: "

$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 80 -j DROP

## HTTPS / PORT 443
$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 443 \
   -m state --state NEW \
   -m hashlimit \
     --hashlimit-name https \
     --hashlimit 20/second \
     --hashlimit-burst 20 \
     --hashlimit-mode srcip \
   -j ACCEPT

$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 443 \
   -m state --state NEW \
   -m hashlimit --hashlimit-above 20/second \
     --hashlimit-mode srcip --hashlimit-name https \
   -j LOG --log-prefix "[FW] HTTPS-flood: "

$FW -A INPUT -p tcp -i $DEV_EXTERN --dport 443 -j DROP

## Antworten auf bestehende Verbindungen erlauben
$FW -A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT
## Logging für alle sonstigen Pakete
$FW -A INPUT $LOG_LIMITER -j LOG --log-prefix "[FW] DENY-INPUT_ACCESS "
## Catch-All DROP
$FW -A INPUT -j DROP

#!/usr/bin/env bash
#
# Simple Firewall-Script with iptables
# only IPv4
#
# (c) by Wutze 2006-18 Version 3.0
#
# This file is copyright under the latest version of the EUPL.
# Please see LICENSE file for your rights under this license.
# Version 1.x
#
# Twitter -> @HuWutze
#

## Zwingend einzutragen
## Eintrag sollte unique sein!
rulename="VPN-FORWARD"

## nicht verändern
## Diese beiden Zeilen erzeugen ein Array, welches in der "ende.sh" eingelesen und
## und entsprechend verarbeitet wird.
count=$(( $count + 1 ))
forwardrule[$count]="$rulename"
## Container"$rulename" definieren
$FW -N $rulename
########################################################
## Angabe ob das Regelset für ein Netzwerk zuständig sein soll oder nur für einen Host
## Wird diese Variable nicht gesetzt oder ist nicht vorhanden, wird das Script
## zwar ordentlich funktionieren, das Logging aber wird nicht korrekt angezeigt,
## da die Firewall sonst nicht nach den einzelnen Netzwerken unterscheiden kann
## Zudem wird "current_object_s" für das definieren der Rückrouten benötigt,
## damit der Router weiß, wohin die Antwortpakete gesendet werden dürfen.
## "current_object_d" kann jedoch leer bleiben.
######
## Source Host or Net
current_object_s[$count]="0.0.0.0/0"
## Destination Host or Net
current_object_d[$count]="0.0.0.0/0"
########################################################

####### VPN Zugriffe
#$FW -A $rulename -s $PRIVATE_VPN1 -o $DEV_DMZ1 -j ACCEPT		## -> pbx.home
#$FW -A $rulename -s $PRIVATE_VPN1 -o $DEV_LAN1 -j ACCEPT		##
####$FW -A $rulename -i $DEV_INTERN -o $DEV_DMZ1 -s 192.168.104.108 -j ACCEPT		##
####$FW -A $rulename -i $DEV_INTERN -o $DEV_LAN1 -s 192.168.104.108 -j ACCEPT		##
####$FW -A $rulename -i $DEV_INTERN -o $DEV_INTERN -s 192.168.104.108 -j ACCEPT		##
$FW -A $rulename -i $DEV_INTERN -d $NET_VPN0 -j ACCEPT		##
$FW -A $rulename -o $DEV_EXTERN -s $NET_VPN0 -j ACCEPT		##

#$FW -t nat -I PREROUTING -p udp -i $DEV_EXTERN --dport 1194 -j DNAT --to 192.168.104.108	##
#$FW -t nat -I PREROUTING -p udp -i $DEV_INTERN --dport 1194 -j DNAT --to 192.168.104.108	##
#$FW -I FORWARD -i $DEV_EXTERN -d 192.168.104.108 -j ACCEPT

$FW -A $rulename -s $NET_VPN0 -o $DEV_DMZ1 -j ACCEPT
$FW -A $rulename -s $NET_VPN0 -o $DEV_LAN1 -j ACCEPT
#$FW -A $rulename -s $NET_VPN0 -o $DEV_EXTERN -j ACCEPT

## VPN in die DMZ verschieben - Vorbereitung!
$FW -t nat -I PREROUTING -p udp -i $DEV_EXTERN --dport 1194 -j DNAT --to 172.16.16.108	##
$FW -t nat -I PREROUTING -p udp -i $DEV_DMZ1 --dport 1194 -j DNAT --to 172.16.16.108	##
$FW -I FORWARD -i $DEV_EXTERN -d 172.16.16.108 -j ACCEPT


## Test VPN3-Server Raspberry WLAN
#$FW -t nat -I PREROUTING -p udp -i $DEV_EXTERN --dport 1194 -j DNAT --to 192.168.104.30	##
#$FW -t nat -I PREROUTING -p udp -i $DEV_DMZ1 --dport 1194 -j DNAT --to 192.168.104.30	##
#$FW -I FORWARD -i $DEV_EXTERN -d 192.168.104.30 -j ACCEPT

## das sollte Tor aktivieren, läuft nicht, später testen
#$FW -A $rulename -s $PRIVATE_VPN1 -d 172.16.16.23 -j ACCEPT
#$FW -t nat -I PREROUTING -s $PRIVATE_VPN1 -p tcp -m multiport --dport 53,80,443,9050 -j DNAT --to 172.16.16.23:9050
#$FW -t nat -I PREROUTING -s $PRIVATE_VPN1 -p udp -m multiport --dport 53 -j DNAT --to 172.16.16.23:9050






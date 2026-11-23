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

## Zwingend einzutragen
## Eintrag sollte unique sein!
rulename="OVPN"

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

$FW -I FORWARD -i $DEV_VPN1 -j ACCEPT
$FW -I FORWARD -o $DEV_VPN1 -j ACCEPT

$FW -A FORWARD -i $DEV_VPN1 -o $DEV_EXTERN -j ACCEPT
$FW -t nat -A POSTROUTING -o $DEV_EXTERN -j MASQUERADE
$FW -t nat -A POSTROUTING -s $NET_VPN1 -o ens18 -j MASQUERADE

#!/usr/bin/env bash
#
# Simple Firewall-Script with iptables
# only IPv4
# Your private Description

rulename="TEST"
count=$(( $count + 1 ))
forwardrule[$count]="$rulename"
$FW -N $rulename
current_object_s[$count]="192.168.100.10/32"
current_object_d[$count]=""

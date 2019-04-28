# Dokumentation zum Firewallscript

Du hast zwei verschiedene Möglichkeiten Deine Firewall aufzubauen.

1. Netzwerk bezogene Konfiguration
2. Host bezogene Konfiguration

Du kannst unter bestimmten Voraussetzungen beide Varianten miteinander kombinieren, das braucht aber eine umfassende Planung und etwas Kenntnisse zur Verwendung von Subnets.

# Ein neues Regelset erstellen

Eine neue Datei beliebigen Namens mit folgendem Inhalt im Verzeichnis ``` rules-available ``` anlegen:

```
#!/usr/bin/env bash
#
# Simple Firewall-Script with iptables
# only IPv4
# Your private Description

rulename="TEST"
count=$(( $count + 1 ))
forwardrule[$count]="$rulename"
$FW -N $rulename
current_object_s[$count]=""
current_object_d[$count]=""
```

Bitte dabei beachten, dass der Wert ``` rulename ``` eindeutig ist und nicht doppelt in Deiner Firewallkonfiguration vorkommt. Sonst wird die Firewall nicht so funktionieren wie Du das möchtest.

Ist die Datei gespeichert wechselst Du in das Verzeichnis ``` rules-enabled ```. Dort legst Du dann einen symbolischen Link mit ``` ln -s ../rules-available/ [dateiname.sh] 20-dateiname.sh ``` an.

**Wichtig!**: Der Link benötigt die Endung *.sh, da die Datei sonst nicht eingelesen/aktiviert wird!

Nach dem Neustart der Firewall ist das Regelset, welches hier mit dem Namen TEST angegeben ist, aktiviert, hat jedoch keinerlei Funktionen.










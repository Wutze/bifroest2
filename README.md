# 🛡️ bifroest – Ein modulares Firewall-Skript für iptables

* 🇬🇧  [English Translation](README_EN.md)

`bifroest2` is a robust, easy-to-understand and modular firewall framework based on `iptables`. This version has been specifically adapted for OpenVPN-WebAdmin and its initial setup.

## 🚀 Schnellstart

```bash
git clone --branch ovpn2 --single-branch https://github.com/Wutze/bifroest2.git /opt/firewall
cd /opt/firewall
./setup-ovpn-fw.sh
./setup-system.sh
```

## 📦 Aufbau

```bash
.
├── helpers
│   └── multitail.conf
├── main
│   ├── ende.sh
│   └── init.sh
├── rules-available
│   ├── 10-vpn.sh
│   ├── 98-input.sh
│   ├── 99-output.sh
│   └── spezial.sh
├── rules-enabled
│   ├── 10-vpn.sh -> ../rules-available/10-vpn.sh
│   ├── 98-input.sh -> ../rules-available/98-input.sh
│   ├── 99-output.sh -> ../rules-available/99-output.sh
│   └── 99-spezial.sh -> ../rules-available/spezial.sh
├── CHANGELOG
├── CONTRIBUTING.md
├── firewall -> ./firewall.sh
├── firewall.conf
├── firewall.sh
├── LICENSE
├── README_EN.md
├── README.md
├── setup-ovpn-fw.sh
└── setup-system.sh

```

### Multitail

Du kannst die Firewall mit Hilfe von multitail einfach überwachen

```bash
multitail -cS bifroest2 -s 2 /var/log/iptables.log 
```

Du musst nur in die Datei /etc/multitail - so du multitail installiert hast - folgendes eintragen:

```bash
######
colorscheme:bifroest2
cs_re:magenta:none
cs_re:blue,,bold:(\[FW\]{1})
#cs_re:green,,bold:DENY-TRANSPORT-ACCESS|DENY-OUTPUT-ACCESS
cs_re:blue,white,bold:(DENY-([ABCDEFGHI]{1})+[A-Z0-9\-]*)
cs_re:red,white,bold:(DENY-([JKLMNOPQR]{1})+[A-Z0-9\-]*)
cs_re:green,white,bold:(DENY-([STUVWXYZ]{1})+[A-Z0-9\-]*)

#cs_re:red,white,bold:DENY-INPUT-ACCESS
cs_re:red,,bold:LOCAL-OUTPUT-DENY

cs_re:yellow,,bold:(ens[0-9]{2})
cs_re:yellow,red,bold:(ppp0)

cs_re:green:(DST=[0-9\.]{4,})
cs_re:black,white:(SRC=[0-9\.]{4,})
cs_re:red,white:(TCP)
cs_re:blue,white:(UDP)

cs_re:red,yellow:(SPT=[0-9]{,5})
cs_re:yellow,red:(DPT=[0-9]{,5})
cs_re:red,,blink:(ICMP)

cs_re:red:error
cs_re:red,,blink:fatal
```

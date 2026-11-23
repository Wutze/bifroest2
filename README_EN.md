# 🛡️ bifroest – A modular firewall script for iptables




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

You can easily monitor the firewall using multitail.

```bash
multitail -cS bifroest2 -s 2 /var/log/iptables.log 
```

If you have multitail installed, simply add the following to its configuration file at /etc/multitail:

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

#!/usr/bin/env bash
# Comprova les 25 regles de l'activitat RA2-A2 (hardening de Linux) i la de GRUB.
# Només llegeix la configuració: no canvia res.
# Ús: sudo bash comprova-hardening.sh
[ "$(id -u)" -eq 0 ] || { echo "Executa'l amb sudo." >&2; exit 2; }
export LC_ALL=C PATH=/usr/sbin:/sbin:/usr/bin:/bin
ok=0; falta=0

regla() { # regla <número> <descripció> <ordre...>
  local n=$1 d=$2; shift 2
  if "$@" >/dev/null 2>&1; then printf 'OK     %-5s %s\n' "$n" "$d"; ok=$((ok+1))
  else printf 'FALTA  %-5s %s\n' "$n" "$d"; falta=$((falta+1)); fi
}
permisos() { [ "$(stat -c '%a %U:%G' "$1")" = "$2" ]; }
SSHD=$(sshd -T 2>/dev/null)
ssh_te() { grep -qix -- "$1" <<<"$SSHD"; }
actiu() { systemctl is-active --quiet "$1" && systemctl is-enabled --quiet "$1"; }
kernel() { # kernel <clau> <valor>: actiu ara i escrit en un fitxer perquè sobrevisqui al reinici
  [ "$(sysctl -n "$1")" = "$2" ] || return 1
  local k=${1//./[./]}
  grep -rqsE "^[[:space:]]*-?${k}[[:space:]]*=[[:space:]]*$2[[:space:]]*$" \
    /etc/sysctl.conf /etc/sysctl.d /run/sysctl.d /usr/lib/sysctl.d /etc/ufw/sysctl.conf
}
kernel2() { kernel "net.ipv4.conf.all.$1" "$2" && kernel "net.ipv4.conf.default.$1" "$2"; }

echo "== 1. SSH"
regla 1.1 "sshd_config 600 root:root"        permisos /etc/ssh/sshd_config "600 root:root"
regla 1.2 "PermitRootLogin no"               ssh_te "permitrootlogin no"
r13() { local v; v=$(awk '$1=="maxauthtries"{print $2}' <<<"$SSHD"); [ -n "$v" ] && [ "$v" -le 4 ]; }
regla 1.3 "MaxAuthTries 4 o menys"           r13
regla 1.4 "X11Forwarding no"                 ssh_te "x11forwarding no"
r15() { ssh_te "clientaliveinterval 300" && grep -qiE '^clientalivecountmax [0-9]+$' <<<"$SSHD"; }
regla 1.5 "ClientAliveInterval 300"          r15
regla 1.6 "AllowGroups sshusers"             ssh_te "allowgroups sshusers"
r17() { grep -qi '^ciphers ' <<<"$SSHD" && ! grep -i '^ciphers ' <<<"$SSHD" | grep -qiE 'cbc|3des|arcfour'; }
regla 1.7 "Sense xifrats CBC ni 3DES"        r17

echo "== 2. Tallafocs i serveis"
UFW=$(ufw status verbose 2>/dev/null)
r21() { grep -q '^Status: active' <<<"$UFW" && systemctl is-enabled --quiet ufw; }
regla 2.1 "UFW actiu"                        r21
r22() { grep -q 'deny (incoming)' <<<"$UFW" && grep -qE '^(22(/tcp)?|OpenSSH) .*(ALLOW|LIMIT)' <<<"$UFW"; }
regla 2.2 "deny incoming i SSH permès"       r22
r23() { grep -qE '^Anywhere on lo .*ALLOW IN' <<<"$UFW" && grep -qE 'DENY IN +127\.0\.0\.0/8' <<<"$UFW"; }
regla 2.3 "Loopback protegit"                r23
r24() { ! systemctl is-active --quiet avahi-daemon.service && ! systemctl is-active --quiet avahi-daemon.socket \
        && ! systemctl is-enabled --quiet avahi-daemon.service; }
regla 2.4 "avahi-daemon desactivat"          r24
r25() { grep -rqsE '^install dccp /(usr/)?bin/(false|true)' /etc/modprobe.d && ! grep -q '^dccp ' /proc/modules; }
regla 2.5 "Mòdul dccp bloquejat"             r25

echo "== 3. Nucli (valor actiu i persistent)"
regla 3.1 "ip_forward = 0"                   kernel net.ipv4.ip_forward 0
regla 3.2 "accept_redirects = 0"             kernel2 accept_redirects 0
regla 3.3 "icmp_echo_ignore_broadcasts = 1"  kernel net.ipv4.icmp_echo_ignore_broadcasts 1
regla 3.4 "rp_filter = 1"                    kernel2 rp_filter 1
regla 3.5 "tcp_syncookies = 1"               kernel net.ipv4.tcp_syncookies 1

echo "== 4. Permisos i entorn"
regla 4.1 "/etc/passwd 644 root:root"        permisos /etc/passwd "644 root:root"
regla 4.2 "/etc/group 644 root:root"         permisos /etc/group "644 root:root"
r43() { [ -z "$(df --local -P | awk 'NR>1{print $6}' | xargs -I{} find {} -xdev -type d -perm -0002 ! -perm -1000 -print -quit 2>/dev/null)" ]; }
regla 4.3 "Sticky bit als directoris 777"    r43
r44() { [ "$(env -i HOME=/root TERM=dumb bash -lc umask 2>/dev/null | tail -1)" = "0027" ]; }
regla 4.4 "umask 027"                        r44

echo "== 5. Auditoria, registres i actualitzacions"
regla 5.1 "auditd actiu"                     actiu auditd
AUD=$(auditctl -l 2>/dev/null)
r52() { grep -qE '/etc/sudoers( |$)' <<<"$AUD" && grep -q '/var/log/sudo.log' <<<"$AUD" \
        && grep -rqsE '^Defaults.*logfile="?/var/log/sudo.log' /etc/sudoers /etc/sudoers.d; }
regla 5.2 "Regles per a sudoers i sudo.log"  r52
r53() { [ -z "$(find /var/log -type f -perm /0137 ! -name 'wtmp*' ! -name 'btmp*' ! -name 'lastlog*' -print -quit)" ]; }
regla 5.3 "/var/log 640 o més estricte"      r53
r54() { apt-config dump | grep -q 'APT::Periodic::Unattended-Upgrade "1"' && systemctl is-enabled --quiet unattended-upgrades; }
regla 5.4 "unattended-upgrades actiu"        r54

echo "== Lliurable 4"
r6() { local p; p=$(stat -c '%a %U:%G' /boot/grub/grub.cfg); [ "$p" = "600 root:root" ] || [ "$p" = "400 root:root" ]; }
regla 1.4.2 "grub.cfg 600 root:root"         r6

echo; echo "Correctes: $ok   Falten: $falta"
[ "$falta" -eq 0 ]

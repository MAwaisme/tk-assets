#!/bin/bash
# STEP 73 - TK ZamZam: refresh theme files only (enterprise exporter copy). Pages + preview already in place from step72.
dario_s73(){
umask 022; TS=$(date -u +%Y%m%d-%H%M); IP=162.241.24.212; HOST=www.tradekingworldwide.com
L=~/public_html/website_c52335d2; B=~/backups-dario/step73-$TS; mkdir -p $B; chmod 700 $B
W(){ wp --path=$L "$@" 2>/dev/null; }
echo "### STEP 73 - TK ZamZam enterprise copy - UTC: $(date -u)"
case "$(W option get home)" in *tradekingworldwide.com*) ;; *) echo " !! wrong folder - stop"; return;; esac
echo " live theme (unchanged): $(W theme list --status=active --field=name)"
[ -f ~/tk-kadence-v40.tgz ] || { echo " !! ~/tk-kadence-v40.tgz missing - stop"; return; }
mkdir -p /tmp/s73-$TS && tar xzf ~/tk-kadence-v40.tgz -C /tmp/s73-$TS || { echo " !! unpack failed"; return; }
php -l /tmp/s73-$TS/tk-kadence/functions.php >/dev/null || { echo " !! functions.php syntax error - stop"; return; }
[ -d $L/wp-content/themes/tk-kadence ] && cp -a $L/wp-content/themes/tk-kadence $B/theme-before
rm -rf $L/wp-content/themes/tk-kadence && cp -a /tmp/s73-$TS/tk-kadence $L/wp-content/themes/ && echo " theme tk-kadence refreshed"
cp /tmp/s73-$TS/dario-preview.php $L/wp-content/mu-plugins/dario-preview.php
php -l $L/wp-content/mu-plugins/dario-preview.php >/dev/null && echo " preview switch ok" || echo " !! preview php error"
W cache flush >/dev/null; rm -rf /tmp/s73-$TS ~/tk-kadence-v40.tgz
echo; for p in / /zamzam-rice/ /zamzam-rice/about/ /zamzam-rice/products/; do
 c=$(curl -sk -m 40 -A 'Mozilla/5.0 Chrome/130' --resolve $HOST:443:$IP -o /tmp/s73.html -w '%{http_code}' "https://$HOST$p?tkprev=k7Qm29xT&nc=$RANDOM")
 printf "  preview %-28s %s  zz=%s\n" "$p" "$c" "$(grep -c 'zz-subnav\|zz-feat\|zz-prod\|Pakistan' /tmp/s73.html)"
done
c=$(curl -sk -m 40 --resolve $HOST:443:$IP -o /tmp/s73.html -w '%{http_code}' "https://$HOST/?nc=$RANDOM")
echo "  LIVE home=$c woodmart=$(grep -c 'themes/woodmart' /tmp/s73.html) <- must be >0"
echo; echo " DONE. Preview: https://$HOST/?tkprev=k7Qm29xT"
rm -f ~/step73.sh
}
dario_s73 2>&1 | tee ~/dario-step73.txt

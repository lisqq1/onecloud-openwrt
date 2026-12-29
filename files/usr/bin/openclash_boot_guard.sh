#!/bin/sh
# OpenClash boot guard - ensures enable=1, GeoData on flash, service running
UPTIME=$(cat /proc/uptime | awk '{print int($1)}')
if [ "$UPTIME" -gt 1200 ]; then exit 0; fi
if [ "$(uci -q get openclash.config.boot_guard)" = "0" ]; then exit 0; fi
if [ "$(uci -q get openclash.config.enable)" != "1" ]; then
    uci set openclash.config.enable=1
    uci commit openclash
    logger -t oc-guard "OpenClash enable was 0, restored to 1"
fi
for f in GeoSite.dat GeoIP.dat; do
    p="/etc/openclash/$f"
    if [ ! -s "$p" ] || [ -L "$p" ]; then
        if [ -s "/etc/openclash/backup/$f" ]; then
            rm -f "$p"
            cp -f "/etc/openclash/backup/$f" "$p"
            logger -t oc-guard "restored $p from backup"
        fi
    fi
done
if ! /etc/init.d/openclash status >/dev/null 2>&1; then
    /etc/init.d/openclash start >/dev/null 2>&1
    logger -t oc-guard "OpenClash inactive, starting..."
fi

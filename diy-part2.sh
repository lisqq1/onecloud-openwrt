#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/10.0.1.5/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
sed -i 's/LEDE/OneCloud/g' package/base-files/files/bin/config_generate

# 替换终端为bash
sed -i 's/\/bin\/ash/\/bin\/bash/' package/base-files/files/etc/passwd

# 修改默认用户名和密码
PASSWD_HASH=$(openssl passwd -6 -salt "onecloud" "liqwerty")
cat >> .config <<EOF
CONFIG_TARGET_ROOTFS_PASSWD_REPLACE=y
CONFIG_TARGET_ROOTFS_PASSWD_USERNAME="lis"
CONFIG_TARGET_ROOTFS_PASSWD_HASH="$PASSWD_HASH"
EOF

# 删除不兼容的S905D补丁 - 修复编译失败问题
for d in target/linux/amlogic/patches-*; do
    rm -f "$d/001-dts-s905d-fix-high-load.patch"
done

# cgroup v2 unified hierarchy: keep kernel cmdline extension + MEMCG, drop legacy cgroupfs-mount
grep -q '^CONFIG_KERNEL_CMDLINE_EXTEND=y$' .config || echo 'CONFIG_KERNEL_CMDLINE_EXTEND=y' >> .config
grep -q '^CONFIG_KERNEL_CMDLINE="cgroup_no_v1=all"$' .config || echo 'CONFIG_KERNEL_CMDLINE="cgroup_no_v1=all"' >> .config
grep -q '^CONFIG_KERNEL_MEMCG=y$' .config || echo 'CONFIG_KERNEL_MEMCG=y' >> .config

# cgroup v2: inject kernel cmdline into amlogic/meson8b kernel config fragment
# (top-level make defconfig drops CONFIG_KERNEL_CMDLINE, so patch kernel config directly)
KCFG=target/linux/amlogic/meson8b/config-6.18
if [ -f "$KCFG" ]; then
    grep -q '^CONFIG_CMDLINE=' "$KCFG" || echo 'CONFIG_CMDLINE="cgroup_no_v1=all"' >> "$KCFG"
    grep -q '^CONFIG_CMDLINE_EXTEND=y' "$KCFG" || echo 'CONFIG_CMDLINE_EXTEND=y' >> "$KCFG"
fi

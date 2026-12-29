# 玩客云 / OneCloud OpenWrt 自动编译

集合常用插件，不定期编译。

## 默认配置（n1 旁路由，IPv4-only）

- 固件默认 IP：`10.0.1.5`（上级网关 `10.0.1.1`）
- SSH：`8022`，root 密码 `liqwerty`；默认用户 `lis` 密码 `liqwerty`
- 已内置 root 的 `authorized_keys`（旧 2023 + 新 2026 公钥），刷机后免密登录直接可用
- 旁路由模式：不发 DHCP（`dhcp.lan.ignore=1`），关闭 IPv6 / RA / DHCPv6 / odhcpd
- watchcat 探测上级网关 `10.0.1.1`，避免公网探测失败触发误重启
- OpenClash：GeoData 落盘并备份、开机守卫脚本与 cron 固化进 `files/`
- 内核内建 `cgroup_no_v1=all` 切到 cgroup v2 统一层级（`CMDLINE_EXTEND` 追加，无需改 U-Boot），Docker 原生支持 memory 限制与 OOM 监控，`-m` 生效

## 使用方法

文件名包含 burn 的为线刷固件，解压后使用 [Amlogic_USB_Burning_Tool](https://androiddatahost.com/khfj4) 烧录。\
红灯闪是在启动中，启动完成后蓝灯常亮。首次启动时间可能会长一些(五分钟左右)。

## 感谢
- 自动编译工作流改自 https://github.com/P3TERX/Actions-OpenWrt
- 玩客云u-boot https://github.com/hzyitc/u-boot-onecloud
- openwrt源码 https://github.com/coolsnowwolf/lede
- 线刷包打包工具 https://github.com/hzyitc/AmlImg
- 打包脚本改自 https://github.com/shiyu1314/openwrt-onecloud
- 所有为openwrt做出贡献的人

# Amlogic / Rockchip / Allwinner OpenWrt

[ophub/amlogic-s9xxx-openwrt](https://github.com/ophub/amlogic-s9xxx-openwrt) 的单 rootfs fork。官方 OpenWrt 最新稳定版，每月 1 日自动编译，新大版本发布后也自动跟上。内核、u-boot 和机型库每周跟 ophub。

`main` 默认编译斐讯 N1（`s905d`）和 T1（`s912-phicomm-t1`），都带 HomeProxy（sing-box）、PassWall2（Xray）、AdGuard Home 和 Docker。新版发布标签为 `OpenWrt_openwrt_main_unified_*`。旧 `passwall2` 固件首次切换请手动刷同机型的升级镜像，保留配置时把 Amlogic Service 的固件标签改为 `_openwrt_main_`。

时区 `Asia/Tokyo`。默认 LAN `10.10.10.1`，登录 `root` / `password`。先改密码。

第一次安装：`*-sysupgrade.img.gz` 写入 SD 或 U 盘，开机后 LuCI → Amlogic Service → Install OpenWrt。以后在 LuCI → 系统 → 备份/升级里刷**同机型**的 `*-sysupgrade.img.gz`，或用 Amlogic Service 在线更新。不要重新压缩镜像。升级只写 boot 和 rootfs，不动 bootloader 和数据分区。

不要从 ophub 的双 rootfs 布局原地迁移。升级前拔掉安装盘。不要改机型的 bootloader 保留区（N1 是 800 MiB）。

透明代理只开一套。要用 AdGuard Home，先执行 `/etc/init.d/adguardhome start`，在 `:3000` 完成向导（DNS 端口填 5353）。若已启用 HomeProxy，先关闭它的 DNS 重定向并应用。执行 `series-adguard enable` 后，AdGuard 监听 53 并转给 dnsmasq:5053，两套代理的 DNS 重定向都保持关闭。`series-adguard disable` 恢复 dnsmasq:53。已有自定义 DNS 链路的设备无需执行这套命令。

新大版本编译失败时，在仓库变量里设 `OPENWRT_SERIES`（如 `v25.12`）暂时停在旧大版本，修好后删掉。

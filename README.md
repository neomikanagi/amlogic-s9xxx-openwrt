# Amlogic / Rockchip / Allwinner OpenWrt

[ophub/amlogic-s9xxx-openwrt](https://github.com/ophub/amlogic-s9xxx-openwrt) 的单 rootfs fork。官方 OpenWrt 最新 `v25.12.x`。内核、u-boot 和机型库仍跟 ophub。

| 分支 | 里面有什么 | 在线升级认的发布 |
|---|---|---|
| `main` | HomeProxy（sing-box）、Docker | `OpenWrt_openwrt_main_*` |
| `passwall2` | PassWall2（Xray）+ AdGuard Home、Docker | `OpenWrt_openwrt_passwall2_*` |

时区 `Asia/Tokyo`。默认 LAN `10.10.10.1`，登录 `root` / `password`。先改密码。

第一次安装：`*-sysupgrade.img.gz` 写入 SD 或 U 盘，开机后 LuCI → Amlogic Service → Install OpenWrt。以后在 LuCI → 系统 → 备份/升级里刷**同机型**的 `*-sysupgrade.img.gz`，或用 Amlogic Service 在线更新。不要重新压缩镜像。升级只写 boot 和 rootfs，不动 bootloader 和数据分区。

不要从 ophub 的双 rootfs 布局原地迁移。升级前拔掉安装盘。不要改机型的 bootloader 保留区（N1 是 800 MiB）。

`passwall2` 镜像的 AdGuard 先在 `:3000` 完成向导（DNS 端口填 5353），再执行 `series-adguard enable`。

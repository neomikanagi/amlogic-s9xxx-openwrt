#!/usr/bin/env bash
#========================================================================================
# This fork's own edits of the OpenWrt source tree, run AFTER upstream's
# config/openwrt_main/diy-part2.sh (so upstream's script stays untouched and keeps
# following upstream).
#
#   cd <openwrt source dir> && diy-part3.sh
#
# The edits of the rootfs files (installer, openwrt-tf, ...) are in stage-rootfs-files.sh.
#========================================================================================
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# ---------------------------------------------------------------- packages ---
# HomeProxy is not in the OpenWrt feeds. The passwall2 branch adds its feeds
# before `feeds update` and does not clone this tree.
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../scripts/series-lib.sh
source "${REPO}/scripts/series-lib.sh"
PROXY="$(tr -d '[:space:]' < "${REPO}/custom/proxy")"
case "${PROXY}" in
    homeproxy) BRANCH=main; series_add_homeproxy "${PWD}" ;;
    passwall2) BRANCH=passwall2; series_passwall_newest_go "${PWD}" ;;
    *) die "custom/proxy must be homeproxy or passwall2" ;;
esac

# luci-app-amlogic updates from releases whose tag contains _openwrt_<branch>_;
# remake builds that string from DISTRIB_SOURCEBRANCH, which upstream's
# diy-part2.sh hard-codes as 'main'. Without this a passwall2 box would
# "update" itself to the HomeProxy image.
REL="package/base-files/files/etc/openwrt_release"
sedx "${REL}" "s/^DISTRIB_SOURCEBRANCH=.*/DISTRIB_SOURCEBRANCH='${BRANCH}'/" "DISTRIB_SOURCEBRANCH='${BRANCH}'"
[[ "$(grep -c '^DISTRIB_SOURCEBRANCH=' "${REL}")" == 1 ]] || die "expected one DISTRIB_SOURCEBRANCH in ${REL}"

# luci-app-dockerman depends on ttyd (container console). ttyd is removed from this fork, so
# drop the dependency; everything else of dockerman works, only the console button does not.
DM="feeds/luci/applications/luci-app-dockerman/Makefile"
[[ -f "${DM}" ]] || die "${DM} not found (feeds not installed?)"
sed -i -E '/^[[:space:]]*\+ttyd[[:space:]]*\\?[[:space:]]*$/d' "${DM}"
! grep -qE '\+ttyd' "${DM}" || die "could not remove the ttyd dependency from ${DM}"

# --------------------------------------------------------- base-files tweaks ---
CFG="package/base-files/files/bin/config_generate"
# NTP pool -> reachable public servers
sedx "${CFG}" 's/0\.openwrt\.pool\.ntp\.org/162.159.200.123/' 162.159.200.123
sedx "${CFG}" 's/1\.openwrt\.pool\.ntp\.org/216.239.35.0/' 216.239.35.0
sedx "${CFG}" 's/2\.openwrt\.pool\.ntp\.org/ntp.nict.jp/' ntp.nict.jp
sedx "${CFG}" 's/3\.openwrt\.pool\.ntp\.org/162.159.200.1/' 162.159.200.1

# ------------------------------------------------ luci-app-amlogic (single rootfs) ---
# The data partition is p3 now (there is no second rootfs), upstream says p4 everywhere.
# (upstream's diy-part2.sh cloned the package into package/luci-app-amlogic)
LA="package/luci-app-amlogic"
[[ -d "${LA}/luci-app-amlogic/root" ]] || {
    rm -rf "${LA}"
    git clone -q -b main --depth=1 https://github.com/ophub/luci-app-amlogic.git "${LA}"
}
LAR="${LA}/luci-app-amlogic"
sedx "${LAR}/root/usr/share/rpcd/acl.d/luci-app-amlogic.json" 's#/mnt/mmcblk\*p4/#/mnt/mmcblk*p3/#' '/mnt/mmcblk*p3/' '/mnt/mmcblk*p4/'
sedx "${LAR}/root/usr/share/rpcd/ucode/luci.amlogic" "s#'p4/'#'p3/'#" "'p3/'" "'p4/'"
sedx "${LAR}/htdocs/luci-static/resources/view/amlogic/config.js" 's#\(/mnt/mmcblk\*p4\)#(/mnt/mmcblk*p3)#' '(/mnt/mmcblk*p3)' '/mnt/mmcblk*p4'

echo "diy-part3: done"

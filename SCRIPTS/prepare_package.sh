#!/bin/bash
clear

### 基础部分 ###
# 使用 O2 级别的优化
sed -i 's/Os/O2/g' include/target.mk
# 更新 Feeds
./scripts/feeds update -a
./scripts/feeds install -a

### 必要的 Patches ###
# 使用 kdae 和 doona 面板
git clone -b master --single-branch --depth 1 https://github.com/QiuSimons/luci-app-daeuniverse.git kdae
rm -rf feeds/packages/net/dae
cp -rf kdae/luci-app-daeuniverse feeds/luci/applications/luci-app-daeuniverse
cp -rf kdae/dae feeds/packages/net/dae
ln -sf ../../../feeds/luci/applications/luci-app-daeuniverse ./package/feeds/luci/luci-app-daeuniverse
rm -rf kdae

### 获取额外的 LuCI 应用、主题 ###
# Nikki
git clone -b main --single-branch --depth 1 https://github.com/nikkinikki-org/OpenWrt-nikki.git nikki
cp -rf nikki/luci-app-nikki feeds/luci/applications/luci-app-nikki
cp -rf nikki/nikki feeds/packages/net/nikki
cp -rf nikki/mihomo-alpha feeds/packages/net/mihomo
ln -sf ../../../feeds/luci/applications/luci-app-nikki ./package/feeds/luci/luci-app-nikki
ln -sf ../../../feeds/packages/net/nikki ./package/feeds/packages/nikki
ln -sf ../../../feeds/packages/net/mihomo ./package/feeds/packages/mihomo
rm -rf nikki

# OpenWrt-Add start
git clone -b master --single-branch --depth 1 https://github.com/QiuSimons/OpenWrt-Add.git OpenWrt-Add
# Add luci-app-bandix based on ebpf
cp -rf OpenWrt-Add/apps/luci-app-bandix/luci-app-bandix feeds/luci/applications/luci-app-bandix
cp -rf OpenWrt-Add/apps/openwrt-bandix/openwrt-bandix feeds/packages/net/openwrt-bandix
ln -sf ../../../feeds/luci/applications/luci-app-bandix ./package/feeds/luci/luci-app-bandix
ln -sf ../../../feeds/packages/net/openwrt-bandix ./package/feeds/packages/openwrt-bandix
rm -rf OpenWrt-Add
# OpenWrt-Add end

# Footstrap theme with randomPic
rm -rf feeds/luci/themes/luci-theme-footstrap
git clone -b main --single-branch --depth 1 https://github.com/msylgj/luci-theme-footstrap.git feeds/luci/themes/luci-theme-footstrap
# WeChatPush
rm -rf feeds/luci/applications/luci-app-wechatpush
git clone -b master --single-branch --depth 1 https://github.com/tty228/luci-app-wechatpush.git feeds/luci/applications/luci-app-wechatpush
# geodata
rm -rf feeds/packages/net/v2ray-geodata
git clone -b main --single-branch --depth 1 https://github.com/msylgj/v2ray-geodata.git feeds/packages/net/v2ray-geodata

### 最后的收尾工作 ###
# Lets Fuck
if [ ! -d "package/base-files/files/usr/bin" ]; then
    mkdir package/base-files/files/usr/bin
fi
cp -f ../SCRIPTS/fuck package/base-files/files/usr/bin/fuck
# 定制化配置
sed -i "s/%D %V %C/Built by OPoA($(date +%Y.%m.%d))@%D %V %C/g" package/base-files/files/usr/lib/os-release
sed -i "/%D/a\ Built by OPoA($(date +%Y.%m.%d))" package/base-files/files/etc/banner
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate
sed -i 's/1608/1800/g' package/emortal/cpufreq/files/cpufreq.uci
sed -i 's/2016/2208/g' package/emortal/cpufreq/files/cpufreq.uci
sed -i 's/1512/1608/g' package/emortal/cpufreq/files/cpufreq.uci
# 生成默认配置及缓存
rm -rf .config

# 清理可能因patch存在的冲突文件
find ./ -name *.orig | xargs rm -rf
find ./ -name *.rej | xargs rm -rf

exit 0

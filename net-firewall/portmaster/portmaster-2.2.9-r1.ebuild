# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"

RPM_COMPRESS_TYPE="none"

inherit rpm linux-info xdg-utils

DESCRIPTION="Portmaster is a free and open-source application firewall and network monitoring"
HOMEPAGE="https://github.com/Safing/portmaster"

BDEPEND="app-arch/rpm"

DEPEND="dev-libs/libayatana-appindicator
	net-firewall/iptables
	net-firewall/nftables
	net-libs/webkit-gtk
	networkmanager? ( net-misc/networkmanager )
	systemd? ( sys-apps/systemd )"
RDEPEND="${DEPEND}"

SRC_URI="https://updates.safing.io/latest/linux_amd64/packages/Portmaster-${PV}-1.x86_64.rpm"

S="${WORKDIR}"

LICENSE="GPL-3"

SLOT="0"

KEYWORDS="~amd64"

IUSE="ipv6 networkmanager +systemd"

RESTRICT="mirror"

pkg_pretend() {

local CONFIG_COMMON_CHECK="~NF_TABLES ~NF_TABLES_INET ~NF_CONNTRACK ~NF_NAT"
local CONFIG_IPV4_CHECK="~NF_CONNTRACK_IPV4 ~NF_TABLES_IPV4 ~NF_DEFRAG_IPV4 ~IP_NF_IPTABLES"
local CONFIG_IPV6_CHECK="~NF_CONNTRACK_IPV6 ~NF_TABLES_IPV6 ~NF_DEFRAG_IPV6 ~IP6_NF_IPTABLES"

CONFIG_CHECK="${CONFIG_COMMON_CHECK}"
CONFIG_CHECK+=" ${CONFIG_IPV4_CHECK}"

use ipv6 && CONFIG_CHECK+=" ${CONFIG_IPV6_CHECK}"

if kernel_is -ge 6 1 197; then
	check_extra_config || die "Check kernel config failed !"
else
	eerror "Safing Portmaster needs kernel >= 6.1.197 !"
fi

}

src_install() {
	doins -r etc || die "doins failed !"
	doins -r usr || die "doins failed !"
	doins -r var || die "doins failed !"

	insopts -m0755
	insinto /usr/lib/${PN}
	doins "${FILESDIR}/${PN}-ui-start.sh" || die "doins failed !"

	dosym -r "/usr/lib/${PN}/${PN}-ui-start.sh" /usr/bin/${PN} || die "dosym failed !"

	insinto /usr/share/pixmaps
	doins "${FILESDIR}/portmaster.png" || die "doins failed !"
}

pkg_postinst() {
	einfo
		xdg_desktop_database_update
		xdg_icon_cache_update
		xdg_mimeinfo_database_update
	einfo
	einfo	"Portmaster application firewall was successfully installed !"
	einfo
	einfo   "You should enable portmaster.service with :"
	einfo	"# systemctl enable --now portmaster"
	einfo
	einfo	"See https://wiki.safing.io/en/home?source=Portmaster for more info"
	einfo
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
	xdg_mimeinfo_database_update
}

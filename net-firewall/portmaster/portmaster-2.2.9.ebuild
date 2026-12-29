# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"

RPM_COMPRESS_TYPE="none"

inherit rpm linux-info xdg-utils

DESCRIPTION="Portmaster is a free and open-source application firewall and network monitoring"
HOMEPAGE="https://github.com/Safing/portmaster"

DEPEND="app-arch/rpm
	dev-libs/libayatana-appindicator
	net-firewall/iptables
	net-firewall/nftables
	net-libs/webkit-gtk
	networkmanager? ( net-misc/networkmanager )"
RDEPEND="${DEPEND}"

SRC_URI="https://updates.safing.io/latest/linux_amd64/packages/Portmaster-${PV}-1.x86_64.rpm"

S="${WORKDIR}"

LICENSE="GPL-3"

SLOT="0"

KEYWORDS="~amd64"

IUSE="ipv6 networkmanager"

RESTRICT="mirror"

pkg_setup() {
	if ! linux_config_exists; then
		eerror "Kernel configuration file doesn't exist."
	elif ! linux_chkconfig_present IP_NF_IPTABLES; then
		eerror "WARNING : CONFIG_IP_NF_TABLES not enabled in kernel."
	fi
	if [ -x "/usr/share/docker/contrib/check-config.sh" ]; then
		einfo "Docker check-config present !"
	else
		eerror "Docker service seems not to be installated !"
		eerror "Please make your checks..."
	fi
}

src_unpck() {
	rpm_src_unpack ${A}
}

src_install() {
	insopts -m0755
	doins -r etc || die "doins failed !"
	doins -r usr || die "doins failed !"
	doins -r var || die "doins failed !"

	insopts -m0755
	insinto /usr/lib/${PN}
	doins "${FILESDIR}/${PN}-ui-start.sh" || die "doins failed !"

	dosym -r "/usr/lib/portmaster/${PN}-ui-start.sh" /usr/bin/portmaster || die "dosym failed !"
	dosym -r "/usr/lib/systemd/system/portmaster.service" \
		/etc/systemd/system/multi-user.target.wants/portmaster.service || die "dosym failed"

	insinto /usr/share/pixmaps
	doins "${FILESDIR}/portmaster.png" || die "doins failed !"
}

pkg_postinst() {
	einfo
		xdg_desktop_database_update
		xdg_icon_cache_update
	einfo
	einfo	"Portmaster Suite was successfully installed !"
	einfo	"See https://wiki.safing.io/en/home?source=Portmaster for more info"
	einfo
}

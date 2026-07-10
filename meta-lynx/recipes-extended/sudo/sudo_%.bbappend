# /etc/sudoers already ends with "@includedir /etc/sudoers.d", so a drop-in is
# enough to grant the interactive account root. Mode must be 0440 or sudo
# refuses to read it.
do_install:append() {
    install -d ${D}${sysconfdir}/sudoers.d
    echo "${LYNX_USER} ALL=(ALL) ALL" > ${D}${sysconfdir}/sudoers.d/lynx
    chmod 0440 ${D}${sysconfdir}/sudoers.d/lynx
}

FILES:${PN} += "${sysconfdir}/sudoers.d/lynx"

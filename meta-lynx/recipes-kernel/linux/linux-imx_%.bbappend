FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://imx93-lynx-lvds-panel.dts"

# Add the Lynx LVDS panel DTB to the build
KERNEL_DEVICETREE:append = " freescale/imx93-lynx-lvds-panel.dtb"

do_configure:prepend() {
    # Copy custom DTS to kernel source tree
    install -m 0644 ${UNPACKDIR}/imx93-lynx-lvds-panel.dts ${S}/arch/arm64/boot/dts/freescale/

    # Add DTB to the freescale DTS Makefile
    if ! grep -q "imx93-lynx-lvds-panel.dtb" ${S}/arch/arm64/boot/dts/freescale/Makefile; then
        echo 'dtb-$(CONFIG_ARCH_MXC) += imx93-lynx-lvds-panel.dtb' >> ${S}/arch/arm64/boot/dts/freescale/Makefile
    fi
}
SUMMARY = "Lynx PCB image with X11 desktop and peripherals"
DESCRIPTION = "Custom image for Lynx PCB based on Quectel SRG093X-W (i.MX93) \
with X11 desktop, LVDS display, LAN, WAN (EG916Q), and Bluetooth"

require recipes-fsl/images/imx-image-core.bb

# X11 / Desktop packages
IMAGE_INSTALL += " \
    packagegroup-core-x11 \
    packagegroup-core-x11-base \
    matchbox-wm \
    matchbox-session \
    matchbox-panel \
    matchbox-keyboard \
    xterm \
    xinit \
    xserver-xorg \
    twm \
    xclock \
    xauth \
    dbus \
    \
    libgpiod \
    libgpiod-tools \
    i2c-tools \
    can-utils \
    iperf3 \
    minicom \
    screen \
    usbutils \
    ethtool \
    tcpdump \
    openssh \
    openssh-sftp-server \
    networkmanager \
    networkmanager-nmcli \
    modemmanager \
    linux-firmware \
    bluez5 \
    bluez5-tools \
    pipewire \
    wireplumber \
"

EXTRA_IMAGE_FEATURES += " \
    x11 \
    x11-base \
    ssh-server-openssh \
    tools-debug \
"

export IMAGE_BASENAME = "lynx-image"

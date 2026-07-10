SUMMARY = "Lynx PCB image with X11 desktop and peripherals"
DESCRIPTION = "Custom image for Lynx PCB based on Quectel SRG093X-W (i.MX93) \
with X11 desktop, LVDS display, LAN, WAN (EG916Q), and Bluetooth"

require recipes-fsl/images/imx-image-core.bb

# imx-image-core adds allow-empty-password and empty-root-password to
# IMAGE_FEATURES. Both accounts below carry a real hash, so drop them --
# otherwise sshd ships PermitEmptyPasswords yes.
IMAGE_FEATURES:remove = "allow-empty-password empty-root-password"

inherit extrausers

EXTRA_USERS_PARAMS = "\
    useradd -m -d /home/${LYNX_USER} -s /bin/bash \
            -G sudo,video,audio,render,dialout,plugdev,tty ${LYNX_USER}; \
    usermod -p '${LYNX_USER_PASSWD_HASH}' ${LYNX_USER}; \
    usermod -p '${LYNX_USER_PASSWD_HASH}' root; \
"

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
    bash \
    sudo \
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
    bluez5-noinst-tools \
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

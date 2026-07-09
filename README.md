# Quectel Yocto (Lynx)

Yocto BSP layer for a custom carrier board ("Lynx") based on the Quectel SR-IMXM-EVB
with an SRG093X-W module (NXP i.MX93).

## Features

- **WAN**: Quectel EG916Q-GL LTE modem (USB CDC)
- **LAN**: RGMII Ethernet
- **Bluetooth**: BLE 5.4 via module
- **Display**: NewHaven NHD-10.1-1024600BF-LSXP-CTP (10.1" LVDS, 1024×600, CTP)
- **OS**: Wayland + XWayland desktop (`fsl-imx-xwayland` distro)

## Repository Structure

```
quacktel_yocto/
├── meta-lynx/              # Custom Yocto layer
│   ├── conf/layer.conf     # Layer configuration
│   ├── recipes-core/       # Custom image recipe (lynx-image)
│   ├── recipes-devtools/   # GCC 15 / Python 3.13 compatibility patches
│   ├── recipes-extended/   # unzip K&R declaration fix
│   ├── recipes-kernel/     # Custom DTS for LVDS panel + backlight
│   └── recipes-support/    # GMP C23 compiler test fix
├── conf/                  # Example build configuration
│   ├── local.conf         # BitBake local config (with Ubuntu 25.10 fixes)
│   └── bblayers.conf       # Layer configuration
└── scripts/
    └── run-build.sh        # Build wrapper script
```

## Prerequisites

- Ubuntu 22.04, 24.04, or 25.10 (patches included for 25.10 / GCC 15)
- 30+ GB free disk space
- 8+ GB RAM
- `repo` tool, `gawk`, `git`, `python3`

## Quick Start

### 1. Initialize the NXP i.MX Yocto BSP

```bash
mkdir ~/yocto && cd ~/yocto

# Install repo tool
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo

# Initialize with NXP i.MX Scarthgap manifest
~/bin/repo init -u https://github.com/nxp-imx/imx-manifest -b imx-linux-scarthgap -m imx-6.6.36-2.1.0.xml
~/bin/repo sync
```

### 2. Add the meta-lynx layer

```bash
cd ~/yocto/sources
git clone https://github.com/klong4/quacktel_yocto.git
ln -s quacktel_yocto/meta-lynx meta-lynx
```

### 3. Configure the build

```bash
source sources/poky/oe-init-build-env bld-xwayland

# Copy example configs (adjust paths as needed)
cp ../sources/quacktel_yocto/conf/local.conf conf/
cp ../sources/quacktel_yocto/conf/bblayers.conf conf/

# Edit bblayers.conf to match your Yocto tree paths
```

### 4. Build the image

```bash
bitbake lynx-image
```

Or use the provided script:

```bash
bash ../sources/quacktel_yocto/scripts/run-build.sh
```

### 5. Flash to the EVB

```bash
# Using NXP uuu tool
uuu -b emmc_all flash.bin rootfs.wic.bz2
```

## Ubuntu 25.10 / GCC 15 Compatibility

The `meta-lynx` layer includes patches for building on Ubuntu 25.10 with GCC 15:

| Component | Issue | Fix |
|-----------|-------|-----|
| `unzip-native` | K&R gmtime/localtime declarations | Patch to remove conflicts |
| `gmp-native` | C23 compiler test failure | Add `-std=gnu17` to test flags |
| `ninja-native` | Python 3.13 `pipes` module removed | Replace with `shlex` |
| `cmake-native` | Missing `#include <cstdint>` | Add include to network.h |
| `rust-llvm-native` | Missing `#include <cstdint>` | Add include + `-include cstdint` flag |
| `qemu-native` | `struct sched_attr` redefinition | Guard with `#ifndef` |
| `pseudo-native` | Path mismatch abort on hardlinks | Don't abort, continue with new entry |
| `bash` | K&R function declarations | `BUILD_CFLAGS += -std=gnu17` |

Additional `local.conf` settings:
- `CXXFLAGS:append:class-native = " -include cstdint"` (global C++ cstdint fix)
- `CXXFLAGS:remove:class-native = " -std=gnu17"` (C flag not valid for C++)
- `CFLAGS:append:class-native = " -std=gnu17 ..."` (C23 compatibility)

## Hardware

- **SoM**: Quectel SRG093X-W (NXP i.MX93, 2× Cortex-A55 + Cortex-M33)
- **Carrier**: Quectel SR-IMXM-EVB
- **WAN Modem**: Quectel EG916Q-GL (LTE Cat 1bis, USB CDC)
- **Display**: NewHaven NHD-10.1-1024600BF-LSXP-CTP
  - 10.1" LVDS, 1024×600, 51.2 MHz pixel clock
  - 8-bit VESA/SPWG, 4-lane
  - CTP: FT5536U-003 (I2C 0x38)
  - Backlight: MP3398EGF, PWM dimming

## License

MIT
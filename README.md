# Quectel Yocto (Lynx)

Yocto BSP layer for a custom carrier board ("Lynx") based on the Quectel
SR-IMXM-EVB with an SRG093X-W module (NXP i.MX93).

## Build baseline

| Component | Value |
|---|---|
| BSP | NXP i.MX **walnascar**, manifest `imx-6.12.49-2.2.0.xml` |
| Kernel | `linux-imx` `lf-6.12.y` (6.12.49) |
| Distro | `fsl-imx-xwayland` |
| Machine | `imx93-11x11-lpddr4x-evk` (stock EVK; `meta-lynx` adds no machine config) |
| Host | Ubuntu 24.04 LTS, GCC 13 |

## Repository Structure

```text
quacktel_yocto/
├── meta-lynx/              # Custom Yocto layer
│   ├── conf/layer.conf     # Layer config + LYNX_USER / LYNX_USER_PASSWD_HASH
│   ├── recipes-core/       # lynx-image, hostname, Klong account
│   ├── recipes-extended/   # sudoers drop-in
│   ├── recipes-graphics/   # xserver-xorg libxshmfence dependency
│   └── recipes-kernel/     # Custom LVDS panel DTS
├── conf/                   # Example build configuration
└── scripts/
    ├── setup-hostfix-tar.sh  # Stage the tar that pseudo can tolerate
    └── run-build.sh          # Build wrapper
```

## Prerequisites

- Ubuntu 24.04 (native or WSL2)
- **An ext4 filesystem.** Yocto cannot build on a Windows drive mounted at
  `/mnt/<letter>` — DrvFs breaks pseudo's hardlink and xattr handling. Under
  WSL, build on a real ext4 disk and keep this checkout as the source of truth.
- ~250 GB free, 8+ GB RAM
- `repo`, `gawk`, `git`, `python3`, `curl`, `zstd`

### The host `tar` problem

Ubuntu 24.04's current `tar` (`1.35+dfsg-3ubuntu0.2`) uses directory-fd
syscalls that `pseudo-native` cannot intercept. Every `do_package` fails with
`got *at() syscall for unknown directory`. Stage the earlier build once:

```bash
bash scripts/setup-hostfix-tar.sh
```

`run-build.sh` puts it ahead of `/usr/bin` on `PATH`. It also clears a stale
`tmp/hosttools/tar` symlink, because bitbake only populates that symlink farm
for tools that are not already linked — so a bad link from an earlier run wins
silently.

## Quick Start

### 1. Initialize the NXP i.MX Yocto BSP

```bash
mkdir -p ~/bin ~/imx-yocto && cd ~/imx-yocto

curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo

~/bin/repo init -u https://github.com/nxp-imx/imx-manifest \
                -b imx-linux-walnascar -m imx-6.12.49-2.2.0.xml
~/bin/repo sync
```

### 2. Add the meta-lynx layer

```bash
cd ~/imx-yocto/sources
git clone https://github.com/klong4/quacktel_yocto.git
ln -s quacktel_yocto/meta-lynx meta-lynx
```

### 3. Configure the build

```bash
mkdir -p ~/imx-yocto/build-lynx/conf
cp ~/imx-yocto/sources/quacktel_yocto/conf/local.conf    ~/imx-yocto/build-lynx/conf/
cp ~/imx-yocto/sources/quacktel_yocto/conf/bblayers.conf ~/imx-yocto/build-lynx/conf/
```

Set a password (see [Accounts](#accounts)), then build:

```bash
bash scripts/run-build.sh            # defaults to lynx-image
```

## Accounts

`lynx-image` creates an interactive account (`Klong` by default) with `sudo`
via `/etc/sudoers.d/lynx`, and gives `root` the same password. Both accounts
are **locked** unless you supply a hash — this repository ships no credential.

```bash
openssl passwd -6 '<password>'
```

Add the result to `build-lynx/conf/local.conf`, escaping **every** `$` as `\$`:

```ini
LYNX_USER_PASSWD_HASH = "\$6\$salt\$hash"
```

The escaping is not optional. `extrausers.bbclass` inlines `EXTRA_USERS_PARAMS`
into a double-quoted shell assignment, so an unescaped `$6$…` is expanded away
into fragments. The build still succeeds; the account is just unusable.

## Artifacts

In `build-lynx/tmp/deploy/images/imx93-11x11-lpddr4x-evk/`:

- `lynx-image-imx93-11x11-lpddr4x-evk.rootfs.wic.zst` (+ `.bmap`)
- `lynx-image-imx93-11x11-lpddr4x-evk.rootfs.tar.zst`
- `imx-boot-imx93-11x11-lpddr4x-evk-sd.bin-flash_singleboot`
- `Image`, `imx93-lynx-lvds-panel.dtb`

## Flashing

The rootfs is zstd-compressed, so decompress before handing it to `uuu`:

```bash
zstd -d lynx-image-imx93-11x11-lpddr4x-evk.rootfs.wic.zst
uuu -b emmc_all imx-boot-imx93-11x11-lpddr4x-evk-sd.bin-flash_singleboot \
                lynx-image-imx93-11x11-lpddr4x-evk.rootfs.wic
```

### Selecting the Lynx device tree

The build deploys `imx93-lynx-lvds-panel.dtb` alongside the stock EVK trees,
but U-Boot boots `imx93-11x11-evk.dtb` by default. Because `meta-lynx` has no
machine config, you must select it at the U-Boot prompt:

```text
setenv fdtfile imx93-lynx-lvds-panel.dtb
saveenv
```

## Hardware

- **SoM**: Quectel SRG093X-W (NXP i.MX93, 2x Cortex-A55 + Cortex-M33)
- **Carrier**: Quectel SR-IMXM-EVB
- **WAN Modem**: Quectel EG916Q-GL (LTE Cat 1bis, USB CDC)
- **Display (Lynx PCB)**: NewHaven NHD-10.1-1024600BF-LSXP-CTP
  - 10.1" LVDS, 1024x600, 51.2 MHz pixel clock, CTP FT5536U-003 (I2C 0x38)

## Known gaps

- `imx93-lynx-lvds-panel.dts` compiles against 6.12.49 but has **never been
  booted**. It was written for kernel 6.6 and the LVDS hardware is not on the
  bench board.
- The bench `quectel-srg093xw` board runs the **Quectel vendor image**, not
  this one: scarthgap 6.6.52, a `fsl,imx93-quectel-srg093x` device tree, and a
  MIPI DSI panel (`panel-jadard-jd9522ts`, 1080x1920). That device tree and
  panel driver are not in any layer here.
- `meta-lynx` defines no machine, so `KERNEL_DEVICETREE` is appended to the
  stock EVK machine rather than owned by the board.
- The flashing commands above are transcribed from NXP's tooling and have not
  been executed against hardware.

# Quacktel Lynx (i.MX93 / SRG093X-W) — build handoff, 2026-07-10

## Where things stand

- `lynx-image` **builds clean**: 13,352 tasks, 0 errors, on the walnascar BSP.
  It has **never been flashed and never been booted.** Everything below is
  verified against the built rootfs, not against hardware.
- The layer was **ported scarthgap → walnascar**. Branch `walnascar-port`,
  3 commits on top of `837cf66`.
- Image identity: hostname **`IMX93-LYNX-612`**, user **`Klong`** (uid 1001 —
  `weston` holds 1000), `sudo` via `/etc/sudoers.d/lynx`. **root shares
  Klong's password.**
- The password hash lives **only** in untracked
  `~/imx-yocto/build-lynx/conf/local.conf`. The repo ships a locked `*`
  default and no credential. Karl has the plaintext.
- `imx93-lynx-lvds-panel.dtb` **compiles** against 6.12.49 and is deployed,
  but nothing boots it (see [What's next](#whats-next-in-order)) and the LVDS
  panel is not on the bench board.

## Build environment

| Item | Value |
|---|---|
| Tree | `~/imx-yocto` in WSL — **ext4** (`/dev/sdd`), ~230 GB free |
| Build dir | `~/imx-yocto/build-lynx` |
| Manifest | `imx-linux-walnascar`, `imx-6.12.49-2.2.0.xml` |
| Kernel | `linux-imx` `lf-6.12.y` (6.12.49) |
| MACHINE / DISTRO | `imx93-11x11-lpddr4x-evk` / `fsl-imx-xwayland` |
| Host | Ubuntu 24.04.3, GCC 13.3, Python 3.12 |
| Build command | `bash scripts/run-build.sh` (defaults to `lynx-image`) |
| Log | `~/imx-yocto/build-lynx/lynx-build.log` |
| Shared with shoebox | `DL_DIR` and `SSTATE_DIR` (`build-shoebox/sstate-cache`) |

**Cannot build from `E:\` / `/mnt/e`.** DrvFs breaks pseudo's hardlink and
xattr handling. The Windows checkout is the source of truth; `meta-lynx` is
rsynced into `~/imx-yocto/sources/meta-lynx` before each build.

## Traps that will bite you again

1. **Host `tar` vs pseudo.** Ubuntu's `tar 1.35+dfsg-3ubuntu0.2` uses `*at()`
   syscalls pseudo cannot intercept — every `do_package` dies with
   `got *at() syscall for unknown directory`. `scripts/setup-hostfix-tar.sh`
   stages `1.35+dfsg-3build1` (pinned sha256). *(SpeedyDisplay solves the same
   problem with `apt-mark hold tar`; either works.)*
2. **bitbake's hosttools farm is sticky.** `setup_hosttools_dir` in
   `base.bbclass` only links a tool **if one is not already linked**, so a
   stale `tmp/hosttools/tar -> /usr/bin/tar` keeps winning even after you fix
   `PATH`. `run-build.sh` removes it.
3. **Password hashes must escape every `$` as `\$`.** `extrausers.bbclass`
   inlines `EXTRA_USERS_PARAMS` into a double-quoted shell assignment, so
   `$6$salt$hash` gets expanded away into fragments. **Fails silently** —
   bitbake exits 0 and the account is simply unusable.
4. **`imx-image-core` forces `allow-empty-password` + `empty-root-password`**
   into `IMAGE_FEATURES`. Setting `EXTRA_IMAGE_FEATURES` does not undo them;
   `lynx-image` uses `IMAGE_FEATURES:remove`. Without that, sshd shipped
   `PermitEmptyPasswords yes` even with a real root password set.
5. **`core.autocrlf=true`** on the Windows checkout would rewrite `.bbappend`
   and `run-build.sh` to CRLF, breaking bitbake shell functions in WSL.
   `.gitattributes` now forces LF.

## Bench board reality — the README used to be wrong

The board on the desk is **not** running this image. Reached over **serial,
COM15 @ 115200** (autologins as root; other CH9114 channels are silent, and
PuTTY must be closed since serial ports are exclusive).

| | Bench `quectel-srg093xw` | What we build |
|---|---|---|
| Distro | `NXP i.MX Release Distro 6.6-scarthgap` | walnascar |
| Kernel | `6.6.52-lts-next-g68a17246d7ed` | 6.12.49 |
| DT `compatible` | `fsl,imx93-11x11-evk`, `fsl,imx93`, **`fsl,imx93-quectel-srg093x`** | stock EVK |
| Display | **MIPI DSI**, `card0-DSI-1`, fb0 1080×1920 | LVDS DTB, 1024×600 |
| Panel driver | `panel-jadard-jd9522ts` ("Quectel MIPI panel") | — |
| LVDS / LDB | **no `ldb` node, 0 dmesg lines** | `imx93-lynx-lvds-panel.dts` |

Neither the `jd9522`/`jadard` driver nor the `srg093x` device tree exists in
**any layer** of the walnascar tree. They live in a Quectel BSP we do not have.

## What was done this session

### Ported meta-lynx to walnascar (commit `f666117`)

- `layer.conf`: `LAYERSERIES_COMPAT` → `scarthgap walnascar` (poky rejected the
  layer outright before this). Added `LYNX_USER` / `LYNX_USER_PASSWD_HASH`.
- `linux-imx_6.6.bbappend` → `linux-imx_%.bbappend`; `${WORKDIR}` →
  `${UNPACKDIR}` (renamed in Yocto 5.x); Makefile edit made idempotent.
- Deleted the 7 GCC 15 / Ubuntu 25.10 host-fix recipes and an **orphaned qemu
  patch no bbappend referenced**. Four of them named recipe versions that do
  not exist on walnascar — a bbappend matching no recipe is a hard parse error.
- `lynx-image`: `bluez5-tools` is not a package `bluez5` produces (never was,
  on any release) → `bluez5-noinst-tools`.
- `xserver-xorg`: added `DEPENDS += "libxshmfence"`. `dri3` is force-enabled by
  `DISTRO_FEATURES`, but meta-freescale strips `dri` on GPU-less i.MX parts
  (`OPENGL_PKGCONFIGS:remove:imxdrm`), removing the only provider of
  `xshmfence.pc`. Shoebox never hit this — `fsl-imx-wayland` has no X server.
- `local.conf`: dropped the GCC 15 workarounds, replaced the removed
  `debug-tweaks` feature, raised parallelism to 16 (32-core host).

### Accounts, docs, reproducibility (commits `f588e79`, `5242719`)

- hostname `IMX93-LYNX-612`; `Klong` + sudo; root given the same password.
- `scripts/setup-hostfix-tar.sh` — the build previously depended on a hand-made
  directory that existed on exactly one machine.
- `.gitattributes` forcing LF.
- README rewritten: it had claimed Ubuntu 25.10 / GCC 15, scarthgap
  `imx-6.6.36-2.1.0`, and an LVDS panel. **None of that was true**, and the
  manifest actually used was recorded nowhere in the repo.

### Three build failures, root-caused

| Failure | Cause |
|---|---|
| `base-files:do_package` | host `tar` vs pseudo (trap 1 + 2) |
| `xserver-xorg:do_configure` | `DRI3 requested, but xshmfence not found` |
| silent — image built fine | password hash shredded by `$` expansion (trap 3) |

## Verified against the built rootfs

- `/etc/hostname` = `IMX93-LYNX-612`; `/etc/hosts` has `127.0.1.1 IMX93-LYNX-612`
- `Klong:x:1001:1001::/home/Klong:/bin/bash`, groups
  `tty dialout sudo audio video plugdev render`
- `/etc/sudoers.d/lynx` = `Klong ALL=(ALL) ALL`, mode 0440;
  `/etc/sudoers` line 122 is `@includedir /etc/sudoers.d`
- root and Klong share one hash; re-hashing the plaintext with the stored salt
  reproduces it byte for byte
- `PermitEmptyPasswords` gone; `PermitRootLogin yes`; `securetty` lists `ttyLP0`
- `imx93-lynx-lvds-panel.dtb`, 51,551 bytes, built against 6.12.49

## Artifacts

`~/imx-yocto/build-lynx/tmp/deploy/images/imx93-11x11-lpddr4x-evk/`

- `lynx-image-imx93-11x11-lpddr4x-evk.rootfs.wic.zst` (+ `.bmap`)
- `lynx-image-imx93-11x11-lpddr4x-evk.rootfs.tar.zst`
- `imx-boot-imx93-11x11-lpddr4x-evk-sd.bin-flash_singleboot`
- `Image`, `imx93-lynx-lvds-panel.dtb`

The rootfs is **zstd**, not bz2 — decompress before `uuu`.

## What's next (in order)

1. **Flash and boot.** Nothing here has touched hardware. The `uuu` commands in
   the README are transcribed from NXP tooling and have not been executed.
2. **Make the Lynx DTB actually load.** U-Boot boots `imx93-11x11-evk.dtb` by
   default; today you must `setenv fdtfile imx93-lynx-lvds-panel.dtb; saveenv`.
   The durable fix is a `conf/machine/lynx-imx93.conf` owning
   `KERNEL_DEVICETREE`, mirroring `meta-speedydisplay`. Deferred because it
   changes `MACHINE` (long rebuild) and cannot be validated without hardware.
3. **Validate the LVDS device tree** once the real panel exists. It was written
   for 6.6 and has only ever been compiled, never probed.
4. Push `walnascar-port` / open a PR.

## Open questions

- Where is the Quectel BSP carrying `panel-jadard-jd9522ts` and the
  `fsl,imx93-quectel-srg093x` device tree? Nothing in our tree has it.
- The vendor board runs **scarthgap 6.6.52** (manifest `imx-6.6.52-2.2.x`).
  Should Lynx follow the vendor baseline instead of walnascar? We chose
  walnascar to match the shoebox tooling, before we knew what the board ran.
- Is the NewHaven LVDS panel still the plan for the Lynx PCB, or has that
  moved to the Quectel MIPI DSI panel?

## Files modified this session

```text
README.md                                              rewritten
HANDOFF.md                                             new
.gitattributes                                         new
conf/local.conf                                        rewritten
conf/bblayers.conf                                     walnascar layer set
scripts/run-build.sh                                   rewritten
scripts/setup-hostfix-tar.sh                           new
meta-lynx/conf/layer.conf                              compat + account vars
meta-lynx/recipes-core/images/lynx-image.bb            users, sudo, features
meta-lynx/recipes-core/base-files/base-files_%.bbappend        new (hostname)
meta-lynx/recipes-extended/sudo/sudo_%.bbappend                new (sudoers.d)
meta-lynx/recipes-graphics/xorg-xserver/xserver-xorg_%.bbappend new (xshmfence)
meta-lynx/recipes-kernel/linux/linux-imx_%.bbappend    renamed from _6.6
meta-lynx/recipes-devtools/{cmake,ninja,pseudo,qemu,rust}/      deleted
meta-lynx/recipes-extended/unzip/                               deleted
meta-lynx/recipes-support/gmp/                                  deleted
```

# DRI3 is switched on by OPENGL_PKGCONFIGS whenever 'opengl' is in
# DISTRO_FEATURES, but meta-freescale drops 'dri' on GPU-less i.MX parts
# (OPENGL_PKGCONFIGS:remove:imxdrm), which takes virtual/mesa -- the only
# provider of xshmfence.pc -- out of the dependency closure. Ask for it
# directly, or meson fails with "DRI3 requested, but xshmfence not found".
DEPENDS += "libxshmfence"

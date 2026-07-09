#!/bin/bash
cd ~/Lynx/yocto
source setup-environment bld-xwayland
exec bitbake imx-image-core

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://fix-llvm-cstdint-gcc15.patch;striplevel=2"

CXXFLAGS:append:class-native = " -Wno-template-body -include cstdint"

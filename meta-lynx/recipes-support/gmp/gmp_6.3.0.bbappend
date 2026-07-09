FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# GMP configure runs internal compiler tests with hardcoded -pedantic
# flags that fail under GCC 15/C23 due to K&R-style declarations.
# Patch adds -std=gnu17 to test flags so K&R declarations are warnings, not errors.
SRC_URI:append:class-native = " file://fix-c23-compiler-test.patch"

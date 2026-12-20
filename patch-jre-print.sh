#!/bin/sh
# Patch the bundled JRE's print service classes so that printing works
# inside the Flatpak sandbox.
#
# The JRE's PrintServiceLookupProvider and UnixPrintService classes hardcode
# /usr/sbin/lpc, which doesn't exist in the sandbox.
#
# We fix this by binary-patching copies of these class files (both strings
# happen to be the same length) and loading them with --patch-module, so
# the JRE's modules image is not modified.

set -e

JIMAGE=/usr/lib/sdk/openjdk25/jvm/openjdk-25/bin/jimage
PATCH_DIR=/app/lib/sweethome3d/cups-patch
EXTRACT_DIR=$(mktemp -d)

"${JIMAGE}" extract --dir "${EXTRACT_DIR}" \
    --include 'regex:/java.desktop/sun/print/(UnixPrintService|PrintServiceLookupProvider)[^/]*\.class' \
    /app/jre/lib/modules

mkdir -p "${PATCH_DIR}"
cp -r "${EXTRACT_DIR}"/java.desktop/* "${PATCH_DIR}"
rm -rf "${EXTRACT_DIR}"

sed -i -e 's|/usr/sbin/lpc|/app/sbin/lpc|g' \
    "${PATCH_DIR}"/sun/print/*.class

sed -i 's|runtime/bin/java |runtime/bin/java --patch-module java.desktop="$PROGRAM_DIR"/cups-patch |' \
    /app/lib/sweethome3d/SweetHome3D \
    /app/lib/sweethome3d/SweetHome3D-Java3D-1_5_2

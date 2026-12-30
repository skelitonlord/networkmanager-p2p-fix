#!/bin/sh
set -eu
cd "$(dirname "$0")"
dpkg-source -x network-manager_1.58.1-1ubuntu3.1.dsc network-manager-1.58.1
patch -d network-manager-1.58.1 -p1 --batch --forward --fuzz=0 < fix.patch
cd network-manager-1.58.1
dpkg-buildpackage -b -us -uc -j6

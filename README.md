# NetworkManager Wi-Fi Direct fix

## Install v1.0.0

Unofficial Ubuntu amd64 build. Requires curl and **network-manager 1.58.1-1ubuntu3.1**.
Run locally: Wi-Fi may disconnect. Do not downgrade a newer system.

```sh
(
  set -eu
  v=1.58.1-1ubuntu3.1
  [ "$(dpkg --print-architecture)" = amd64 ] &&
    [ "$(dpkg-query -W -f='${Version}' network-manager)" = "$v" ] ||
    { echo "Unsupported architecture or version"; exit 1; }
  mkdir -p "$HOME/nm-p2p-rollback"
  cd "$HOME/nm-p2p-rollback"
  apt-get download "network-manager=$v"
  curl -fL -o fixed.deb https://github.com/skelitonlord/networkmanager-p2p-fix/releases/download/v1.0.0/network-manager-p2p_1.58.1-1ubuntu3.1_amd64.deb
  echo 'b892c3d11b01cb7e98d18050983ed0431465b68c7e616424ec04b979b41506e0  fixed.deb' | sha256sum -c -
  sudo dpkg -i ./fixed.deb
)
```

Reboot after installation. Ubuntu updates can replace this same-version build.
Keep security updates enabled.

## Restore Ubuntu's package

Run before upgrading, then reboot:

```sh
[ "$(dpkg-query -W -f='${Version}' network-manager)" = 1.58.1-1ubuntu3.1 ] &&
  sudo dpkg -i "$HOME/nm-p2p-rollback/network-manager_1.58.1-1ubuntu3.1_amd64.deb"
```

## Scope

Preserves externally created Wi-Fi Direct groups when no group-start handler
is listening. Does not automate pairing or IP setup. Tested using a temporary
daemon override on a Legion Go with a Pixel Tablet, not a full package install.

## Rebuild

Download the three Ubuntu source files (`.dsc`, `.orig.tar.bz2`, `.debian.tar.xz`)
from the [release](https://github.com/skelitonlord/networkmanager-p2p-fix/releases/tag/v1.0.0)
into the checkout. Enable matching Ubuntu source repositories, then run:

```sh
sudo apt-get install build-essential dpkg-dev patch
sudo apt-get --no-remove build-dep network-manager=1.58.1-1ubuntu3.1
sh build.sh
```

The patch includes the private D-Bus regression test. See LICENSE and the
source package for license terms.

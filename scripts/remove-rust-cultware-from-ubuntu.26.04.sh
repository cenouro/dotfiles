# Script that removes Rust-based coreutils and sudo from Ubuntu 26.04,
# enforcing the use of GNU's coreutils and sudo's "original"
# implementation.
#
# You can check which version is being used with:
# $ sudo --version
# $ ls   --version



sudo update-alternatives --set sudo /usr/bin/sudo.ws



# Notice the trailing '-' on coreutils-from-uutils, used to remove the
# package even though "apt install" is being executed. This package
# has to be removed at the same time the other one is installed to
# ensure both operations are run in the same transaction, thus
# avoiding dependency conflicts.
sudo DEBIAN_FRONTEND=noninteractive \
     apt --yes --quiet install --allow-remove-essential \
     coreutils-from-gnu \
     coreutils-from-uutils- \
    | grep --invert-match \
           -e "diversion of" \
           -e "dpkg: warning: overriding problem because --force" \
           -e "dpkg: warning: this is a protected package"

cat <<EOF | sudo tee /etc/apt/preferences.d/blacklist-coreutils-from-uutils > /dev/null
Package: coreutils-from-uutils
Pin: release a=*
Pin-Priority: -10
EOF

sudo chown root:root /etc/apt/preferences.d/blacklist-coreutils-from-uutils
sudo chmod 644       /etc/apt/preferences.d/blacklist-coreutils-from-uutils

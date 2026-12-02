#!/bin/bash

# Clear Screen
tput reset 2>/dev/null || clear

# Colours (or Colors in en_US)
RED='\033[0;31m'
GREEN='\033[0;32m'
PURPLE='\033[0;35m'
BLUE='\033[0;34m'
NORMAL='\033[0m'

# Abort Function
function abort(){
    [ ! -z "$@" ] && echo -e ${RED}"${@}"${NORMAL}
    exit 1
}

# Banner
function __bannerTop() {
	echo -e \
	${GREEN}"
	██████╗░██╗░░░██╗███╗░░░███╗██████╗░██████╗░██╗░░██╗
	██╔══██╗██║░░░██║████╗░████║██╔══██╗██╔══██╗╚██╗██╔╝
	██║░░██║██║░░░██║██╔████╔██║██████╔╝██████╔╝░╚███╔╝░
	██║░░██║██║░░░██║██║╚██╔╝██║██╔═══╝░██╔══██╗░██╔██╗░
	██████╔╝╚██████╔╝██║░╚═╝░██║██║░░░░░██║░░██║██╔╝╚██╗
	╚═════╝░░╚═════╝░╚═╝░░░░░╚═╝╚═╝░░░░░╚═╝░░╚═╝╚═╝░░╚═╝
	"${NORMAL}
}

# Welcome Banner
printf "\e[32m" && __bannerTop && printf "\e[0m"

# Minor Sleep
sleep 1

if [[ "$OSTYPE" == "linux-gnu" ]]; then

    if command -v apt > /dev/null 2>&1; then

        echo -e ${PURPLE}"Ubuntu/Debian Based Distro Detected"${NORMAL}
        sleep 1
        echo -e ${BLUE}">> Updating apt repos..."${NORMAL}
        sleep 1
	    sudo apt -y update -o Acquire::Retries=3 || sudo apt -y update || abort "Setup Failed!"
        # Best effort: enable universe/multiverse for non-free archivers
        sudo add-apt-repository -y universe multiverse >/dev/null 2>&1 || true
        sudo add-apt-repository -y multiverse >/dev/null 2>&1 || true
        sudo apt -y update -o Acquire::Retries=3 || true
        sleep 1
        echo -e ${BLUE}">> Installing Required Packages..."${NORMAL}
        sleep 1
        # Non-free/optional archivers (unace, rar, p7zip-rar, liblz4-tool) are not
        # available on every apt index; install them best-effort so one missing
        # package cannot abort the whole run.
        sudo apt install -y unace unrar zip unzip p7zip-full p7zip-rar 7zip sharutils rar uudeview mpack arj cabextract device-tree-compiler liblzma-dev brotli liblz4-tool lz4 axel gawk aria2 detox cpio rename liblz4-dev jq git-lfs unar unrar-free || {
            echo -e ${BLUE}">> Bulk install failed, retrying package by package..."${NORMAL}
            for pkg in 7zip p7zip-full sharutils uudeview cabextract device-tree-compiler liblzma-dev brotli lz4 axel gawk aria2 detox cpio rename liblz4-dev jq git-lfs unar unrar-free zip unzip unace unrar p7zip-rar rar mpack arj liblz4-tool; do
                sudo apt install -y "$pkg" >/dev/null 2>&1 || echo -e ${PURPLE}">> [WARN] Could not install: $pkg (continuing)"${NORMAL}
            done
        }
        # Verify the tools the dumper actually relies on
        missing_tools=0
        for cmd in git git-lfs tar xz lz4 aria2c detox gawk jq rename unzip zip curl; do
            command -v "$cmd" >/dev/null 2>&1 || { echo -e ${RED}">> Missing required tool: $cmd"${NORMAL}; missing_tools=1; }
        done
        command -v 7zz >/dev/null 2>&1 || command -v 7z >/dev/null 2>&1 || { echo -e ${RED}">> Missing required tool: 7zz/7z (p7zip-full or 7zip)"${NORMAL}; missing_tools=1; }
        [[ "$missing_tools" = 1 ]] && abort "Setup Failed!"
        echo -e ${GREEN}">> Package check passed."${NORMAL}

    elif command -v dnf > /dev/null 2>&1; then

        echo -e ${PURPLE}"Fedora Based Distro Detected"${NORMAL}
        sleep 1
	    echo -e ${BLUE}">> Installing Required Packages..."${NORMAL}
	    sleep 1

	    # "dnf" automatically updates repos before installing packages
        sudo dnf install -y unace unrar zip unzip sharutils uudeview arj cabextract file-roller dtc brotli axel aria2 detox cpio lz4 xz-devel p7zip p7zip-plugins git-lfs || abort "Setup Failed!"

    elif command -v pacman > /dev/null 2>&1; then

        echo -e ${PURPLE}"Arch or Arch Based Distro Detected"${NORMAL}
        sleep 1
	    echo -e ${BLUE}">> Installing Required Packages..."${NORMAL}
	    sleep 1

        sudo pacman -Syyu --needed --noconfirm >/dev/null || abort "Setup Failed!"
        sudo pacman -Sy --noconfirm unace unrar p7zip sharutils uudeview arj cabextract file-roller dtc brotli axel gawk aria2 detox cpio lz4 jq git-lfs || abort "Setup Failed!"

    fi

elif [[ "$OSTYPE" == "darwin"* ]]; then

    echo -e ${PURPLE}"macOS Detected"${NORMAL}
    sleep 1
	echo -e ${BLUE}">> Installing Required Packages..."${NORMAL}
	sleep 1
    brew install protobuf xz brotli lz4 aria2 detox coreutils p7zip gawk git-lfs || abort "Setup Failed!"

fi

sleep 1

# Install `uv`
if ! command -v uv > /dev/null ; then
    echo -e ${BLUE}">> Installing uv for python packages..."${NORMAL}
    sleep 1
    bash -c "$(curl -sL https://astral.sh/uv/install.sh)" || abort "Setup Failed!"
fi

# Done!
echo -e ${GREEN}"Setup Complete!"${NORMAL}

# Exit
exit 0

#!/bin/bash

set -e

echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "HALLO!!!! :DDDDDDDDDDDDDDDDDDDDDDDDD"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"

echo "Checking sudo permissions..."
if ! command -v sudo &> /dev/null; then
    echo "WARNING: 'sudo' is not installed!"
    echo "Log in as root with 'su -' and run: apt install sudo && usermod -aG sudo your_username"
    echo "Then restart your PC and run this script."
    exit 1
fi

echo "Detecting Linux Distribution..."
OS_ID=$(grep -E '^ID=' /etc/os-release | cut -d= -f2 | tr -d '"')
VERSION_CODENAME=$(grep -E '^VERSION_CODENAME=' /etc/os-release | cut -d= -f2 | tr -d '"')

if [ "$OS_ID" = "linuxmint" ]; then
    UBUNTU_CODENAME=$(grep -E '^UBUNTU_CODENAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
    if [ ! -z "$UBUNTU_CODENAME" ]; then
        VERSION_CODENAME="$UBUNTU_CODENAME"
    elif [ "$VERSION_CODENAME" = "zena" ]; then
        VERSION_CODENAME="noble"
    elif [ "$VERSION_CODENAME" = "wilma" ]; then
        VERSION_CODENAME="noble"
    elif [ "$VERSION_CODENAME" = "virginia" ]; then
        VERSION_CODENAME="jammy"
    fi
fi

echo "Detected System: ID=$OS_ID, Target Codename for Repositories=$VERSION_CODENAME"

read -p "Wanna install flatpak? (y/n): " scegli

case "$scegli" in
    [yY])
        echo "oki doki. . . "
        sudo apt install flatpak gnome-software-plugin-flatpak -y
        echo "Adding Flathub..."
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        ;;
    *)
        echo "I already know you'll end up needing it anyway"
        ;;
esac

read -p "Which browser do you want?? [brave/firefox/vivaldi/chromium/none]: " browser

case "$browser" in
    firefox)
        echo "installing firefox. . ."
        sudo apt install firefox -y
        ;;
    brave)
        echo "installing brave. . ."
        sudo apt install curl -y
        sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
        
        if [ "$OS_ID" = "debian" ]; then
            sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
        else
            echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" | sudo tee /etc/apt/sources.list.d/brave-browser-release.list
        fi
        sudo apt update
        sudo apt install brave-browser -y
        ;;
    vivaldi)
        echo "installing vivaldi. . ."
        sudo apt -y install wget gnupg2 software-properties-common
        curl -fsSL https://repo.vivaldi.com/archive/linux_signing_key.pub | sudo gpg --dearmor -o /usr/share/keyrings/vivaldi-browser.gpg
        echo "deb [signed-by=/usr/share/keyrings/vivaldi-browser.gpg arch=$(dpkg --print-architecture)] https://repo.vivaldi.com/archive/deb/ stable main" | sudo tee /etc/apt/sources.list.d/vivaldi-archive.list
        sudo apt update
        sudo apt -y install vivaldi-stable
        ;;
    chromium)
        echo "installing chromium. . ."
        sudo apt install chromium -y
        ;;
    *) 
        echo "oki doki no browser"
        ;;
esac

read -p "Do you want to install LibreOffice (English version)? [y/n]: " lboffice

case "$lboffice" in
    [yY])
        echo "Installing LibreOffice in English..."
        sudo apt update
        sudo apt install libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-help-en-us -y
        ;;
    *)
        echo "oki doki no libreoffice"
        ;;
esac

read -p "Wanna make your terminal beautiful with Fish Shell and Fastfetch? [y/n]: " terminal_rice

case "$terminal_rice" in
    [yY])
        echo "Installing Fish shell..."
        sudo apt update
        sudo apt install fish curl wget -y

        echo "Installing Fastfetch..."
        if apt-cache show fastfetch &>/dev/null; then
            sudo apt install fastfetch -y
        else
            echo "Fastfetch not found in repositories. Fetching official .deb from GitHub..."
            FASTFETCH_URL=$(curl -s https://api.github.com/repos/fastfetch-cli/fastfetch/releases/latest | grep "browser_download_url.*linux-amd64.deb" | cut -d '"' -f 4)
            wget -q --show-progress -O fastfetch.deb "$FASTFETCH_URL"
            sudo apt -y install ./fastfetch.deb && rm -f fastfetch.deb
        fi

        echo "Configuring Fish to launch Fastfetch automatically..."
        mkdir -p "$HOME/.config/fish"
        
        tee "$HOME/.config/fish/config.fish" > /dev/null <<'EOF'
if status is-interactive
    fastfetch
end
EOF

        echo "Setting Fish as your default shell..."
        sudo chsh -s /usr/bin/fish "$USER"
        echo "Terminal setup complete! Next time you open a terminal, Fish and Fastfetch will be waiting for you."
        ;;
    *)
        echo "oki doki keeping default terminal settings"
        ;;
esac

read -p "Wanna install Bauh App Manager? [y/n]: " bazzy

case "$bazzy" in
    [yY])
        echo "Installing Bauh..."
        sudo apt update
        sudo apt install -y python3-pip python3-venv pipx
        export PATH="$HOME/.local/bin:$PATH"
        pipx ensurepath
        pipx install bauh
        ;;
    *)
        echo "oki doki no bauh"
        ;;
esac
   
read -p "Do you want to install GPU/CPU Graphic Drivers? [y/n]: " gputesta

case "$gputesta" in
    [yY])
        echo "Detecting hardware for graphics..."
        
        if lshw -C display 2>/dev/null | grep -iq nvidia || lspci | grep -iq nvidia; then
            echo "NVIDIA GPU detected. Installing official drivers..."
            if [ "$OS_ID" = "debian" ]; then
                sudo apt -y install nvidia-driver firmware-misc-nonfree
            else
                sudo apt -y install nvidia-driver-535 firmware-misc-nonfree || sudo apt -y install nvidia-driver firmware-misc-nonfree
            fi
        fi

        if lshw -C display 2>/dev/null | grep -iq amd || lspci | grep -iq "vga.*amd"; then
            echo "AMD GPU detected. Installing open-source drivers and Vulkan..."
            if [ "$OS_ID" = "debian" ]; then
                sudo apt -y install firmware-amd-graphics mesa-vulkan-drivers libgl1-mesa-dri libglx-mesa0 libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386
            else
                sudo apt -y install mesa-vulkan-drivers libgl1-mesa-dri libglx-mesa0 libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386
            fi
        fi

        if lshw -C display 2>/dev/null | grep -iq intel || lspci | grep -iq "vga.*intel"; then
            echo "Intel GPU detected. Installing drivers and hardware acceleration..."
            if [ "$OS_ID" = "debian" ]; then
                sudo apt -y install intel-media-va-driver-non-free mesa-vulkan-drivers libgl1-mesa-dri libglx-mesa0 libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386
            else
                sudo apt -y install intel-media-va-driver mesa-vulkan-drivers libgl1-mesa-dri libglx-mesa0 libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386
            fi
        fi
        ;;
    *)
        echo "Skipping GPU drivers check"
        ;;
esac

read -p "Do you want to install Universal Peripherals Drivers (Wi-Fi, Bluetooth, Audio)? [y/n]: " periph

case "$periph" in
    [yY])
        echo "Installing universal microcodes and Wi-Fi/Bluetooth firmware..."
        
        if [ "$OS_ID" = "debian" ]; then
            sudo apt -y install amd64-microcode intel-microcode
            sudo apt -y install firmware-linux firmware-linux-nonfree firmware-iwlwifi firmware-realtek firmware-atheros bluez bluez-tools
        else
            sudo apt -y install ubuntu-restricted-extras || true
            sudo apt -y install bluez bluez-tools firmware-sof-signed
        fi
        echo "Peripheral drivers update completed!"
        ;;
    *)
        echo "Skipping peripheral drivers"
        ;;
esac

echo "Setting up nftables Firewall..."
sudo apt -y install nftables
sudo systemctl enable --now nftables
sudo cp /etc/nftables.conf /etc/nftables.conf.bak 2>/dev/null || true

sudo tee /etc/nftables.conf > /dev/null <<'EOF'
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
    chain input {
        type filter hook input priority filter; policy drop;
        iifname "lo" accept
        ct state established,related accept
        tcp dport ssh accept
        icmp type echo-request limit rate 1/second accept
    }
    chain forward {
        type filter hook forward priority filter; policy drop;
    }
    chain output {
        type filter hook output priority filter; policy accept;
    }
}
EOF

sudo systemctl restart nftables

read -p "Wanna install gaming apps? [y/n]: " game

case "$game" in
    [yY])
        echo "Installing gaming setup..."

        echo "Enabling 32-bit architecture..."
        sudo dpkg --add-architecture i386

        echo "Installing prerequisite tools (wget, gnupg2)..."
        sudo apt update
        sudo apt install -y wget gnupg2 software-properties-common curl

        echo "Setting up WineHQ and Lutris keys based on OS detection..."
        sudo mkdir -p /etc/apt/keyrings
        
        sudo wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
        
        if [ "$OS_ID" = "debian" ]; then
            echo "deb [signed-by=/etc/apt/keyrings/winehq-archive.key] https://dl.winehq.org/wine-builds/debian bookworm main" | sudo tee /etc/apt/sources.list.d/winehq.list
            sudo wget -q -O - https://download.opensuse.org/repositories/home:/strycore/Debian_12/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/lutris.gpg
            echo "deb [signed-by=/etc/apt/keyrings/lutris.gpg] https://download.opensuse.org/repositories/home:/strycore/Debian_12/ ./" | sudo tee /etc/apt/sources.list.d/lutris.list
        else
            echo "deb [signed-by=/etc/apt/keyrings/winehq-archive.key] https://dl.winehq.org/wine-builds/ubuntu/ $VERSION_CODENAME main" | sudo tee /etc/apt/sources.list.d/winehq.list
            sudo add-apt-repository ppa:lutris-team/lutris -y
        fi
        
        echo "Updating package lists with new keys..."
        sudo apt update
        
        echo "Installing Steam, WineHQ Staging & Lutris..."
        if [ "$OS_ID" = "debian" ]; then
            sudo apt -y install steam-installer libgl1-mesa-dri:i386 libgl1:i386
        else
            sudo apt -y install steam libgl1-mesa-dri:i386 libgl1:i386
        fi
        sudo apt -y install --install-recommends winehq-staging lutris

        echo "Installing Heroic Launcher..."
        HEROIC_URL=$(curl -s https://api.github.com/repos/Heroic-Games-Launcher/HeroicGamesLauncher/releases/latest | grep "browser_download_url.*amd64.deb" | cut -d '"' -f 4)
        wget -q --show-progress -O heroic.deb "$HEROIC_URL"
        sudo apt -y install ./heroic.deb && rm -f heroic.deb

        echo "Installing Discord..."
        wget -q --show-progress -O discord.deb "https://discord.com/api/download?platform=linux&format=deb"
        sudo apt -y install ./discord.deb && rm -f discord.deb

        echo "Installing Protontricks and ProtonUp-Qt..."
        sudo apt -y install python3-pip python3-venv pipx
        export PATH="$HOME/.local/bin:$PATH"
        pipx ensurepath
        pipx install protontricks

        PROTONUP_URL=$(curl -s https://api.github.com/repos/DavidoTek/ProtonUp-Qt/releases/latest | grep "browser_download_url.*AppImage" | cut -d '"' -f 4 | head -n 1)
        wget -q -O ProtonUp-Qt.AppImage "$PROTONUP_URL"
        chmod +x ProtonUp-Qt.AppImage
        mkdir -p ~/Applications
        mv ProtonUp-Qt.AppImage ~/Applications/
        ;;
    *)
        echo "no problem!!"
        ;;
esac

echo "Step 8: Final system update and upgrade"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "Configuring official repositories and performing final updates..."
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
if [ "$OS_ID" = "debian" ]; then
    sudo sed -i '/^deb http:\/\/deb.debian.org\/debian\/ bookworm main/ s/$/ contrib non-free non-free-firmware/' /etc/apt/sources.list
fi

sudo apt update && sudo apt upgrade -y

echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "Everything is ready for your Linux system! <3"
echo "if there's a bug, send a feedback on github:straykitty78"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"

read -p "Do you want to reboot your PC now to apply all changes? (y/n): " ribu

case "$ribu" in
    [yY])
        echo "Rebooting your system now... Bye bye!"
        sudo reboot
        ;;
    *)
        echo "Remember to manually reboot your system later to properly load drivers and firmware!"
        echo "Enjoy your setup!"
        ;;
esac

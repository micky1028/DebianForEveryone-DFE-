#!/bin/bash

set -e

echo "Checking sudo permissions..."
sleep 2
if ! command -v sudo &> /dev/null; then
    echo "WARNING: 'sudo' is not installed!"
    echo "Log in as root with 'su -' and run: apt install sudo && usermod -aG sudo your_username"
    echo "Then restart your PC and run this script."
    exit 1
fi

sudo apt install lolcat -y

echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "HALLO!!!! :DDDDDDDDDDDDDDDDDDDDDDDDD"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "This script will help you set up your Linux system with essential software and configurations."
echo "Please ensure you have a stable internet connection and run this script with sudo privileges."
echo "credits to: "

cat << 'EOF' | lolcat
  ██████  ████████ ██████   █████  ██    ██ ██   ██ ██ ████████ ████████ ██    ██ ███████  █████  
 ██          ██    ██   ██ ██   ██  ██  ██  ██  ██  ██    ██       ██     ██  ██       ██ ██   ██ 
  █████      ██    ██████  ███████   ████   █████   ██    ██       ██      ████       ██   █████  
      ██     ██    ██   ██ ██   ██    ██    ██  ██  ██    ██       ██       ██       ██   ██   ██ 
 ██████      ██    ██   ██ ██   ██    ██    ██   ██ ██    ██       ██       ██       ██    █████  
EOF
echo -e "\e[0m"
echo "in 5 seconds the setup process will start. . ."
sleep 5

for i in 5 4 3 2 1; do
    echo "$i..."
    sleep 1
done
echo "Starting the setup process..."

echo -e "\e[1;33m"
echo "Detecting Linux Distribution..."
sleep 2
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
echo -e "\e[1;31m"
echo "Detected System: ID=$OS_ID, Target Codename for Repositories=$VERSION_CODENAME"



sudo apt install flatpak gnome-software-plugin-flatpak -y
echo "Adding Flathub..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
echo -e "\e[1;34m"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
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
sudo apt update
sudo apt install build-essential cmake git
sudo apt install libsfml-dev libopencv-dev
mkdir build && cd build


echo -e "\e[1;35m"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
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
echo -e "\e[1;32m"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
read -p "Wanna make your terminal beautiful with Fish Shell and Fastfetch? [y/n]: " terminal_rice

case "$terminal_rice" in
    [yY])
        echo "Installing Fish shell..."
        sudo apt update
        sudo apt install fish curl wget -y
        #fish_config theme choose "Base16 Default Dark"
        #fish_config theme save
        #set -U fish_greeting "to modify your fish shell do (fish_config)"
        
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

echo -e "\e[1;33m"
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

echo -e "\e[1;34m"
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

echo -e "\e[1;35m"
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

echo "Step 8: Final system update and upgrade"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "Configuring official repositories and performing final updates..."
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
if [ "$OS_ID" = "debian" ]; then
    sudo sed -i '/^deb http:\/\/deb.debian.org\/debian\/ bookworm main/ s/$/ contrib non-free non-free-firmware/' /etc/apt/sources.list
fi

sudo apt update && sudo apt upgrade -y
echo -e "\e[1;35m"
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
echo "Everything is ready for your Linux system! <3"
echo "if there's a bug, send a feedback on github:straykitty78"
echo -e '\e]8;;https://github.com/micky1028\e\\click me (GitHub)\e]8;;\e\\'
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

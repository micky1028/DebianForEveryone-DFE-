# 🚀 Etherean - Configuration Wizards

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Open Source](https://img.shields.io/badge/Open-Source-green.svg)](https://opensource.org/)

The mission of **Etherean** is to break down the barriers of entry to the Linux world, eliminating terminal intimidation and hours spent on tedious post-installation setups. This repository contains the official interactive configuration scripts designed to transform a clean Linux installation into a fully featured, secure, and sleek system with just a single command.

This project is born from the intersection of Operating System development (OS Dev), automation, and **Cybersecurity** studies.

---

## 🌟 Project Philosophy
Many users abandon Linux because they are intimidated by the command line or overwhelmed by the complexity of configuring graphics drivers, setting up firewalls, or enabling 32-bit architectures for gaming.

**Etherean** solves this problem by automating the entire post-installation workflow through interactive `.sh` scripts that ask the user simple Yes/No questions. 

The project is **100% Open Source** (GPL v3 License) to guarantee complete transparency, security, and code auditability by the community.

---

## 🛠️ What is Automated?

- **Intelligent Distro Detection:** Automatically identifies your distribution (Debian, Ubuntu, Mint) and translates repository codenames
- **Hardware & Drivers:** Auto-detects your GPU (Nvidia, AMD, or Intel) and installs the official drivers, CPU microcodes, and proprietary firmware for Wi-Fi and Bluetooth.
- **Advanced Security:** Configures and immediately activates a robust firewall based on `nftables` to block unauthorized incoming traffic.
- **Gaming Ready:** Enables 32-bit architecture and installs Steam, WineHQ (Staging), Lutris, Heroic Games Launcher, and Protontricks in one go.
- **Productivity & Web:** Installs LibreOffice (clean English setup) and lets you choose your preferred browser (Brave, Firefox, Vivaldi, Chromium).
- **Terminal Aesthetics (Rice):** Configures the modern `Fish` shell as default (with auto-suggestions and syntax highlighting) and sets up `Fastfetch` to display system info automatically every time you open the terminal.

---

## 📂 Repository Structure

The project is currently expanding to cover the three major families of the Linux ecosystem:

- 🔹 **`Etherean_config.sh`** (Available): Optimized script for **Debian-based** systems (Debian 12, Ubuntu, Linux Mint).
- 🔸 **`Etherean_arch.sh`** (*Coming Soon*): Variant for **Arch-based** systems (Arch Linux, EndeavourOS, Manjaro) with native AUR helper integration.
- 🔻 **`Etherean_fedora.sh`** (*Coming Soon*): Variant for **Fedora/RHEL-based** systems utilizing the DNF package manager and RPM Fusion repositories.

---

## 🚀 How to Run the Script (Debian/Mint/Ubuntu)

Open the terminal on your fresh installation and run these simple commands:
```bash
git clone https://github.com/micky1028/DebianForEveryone-DFE-.git

cd DebianForEveryone-DFE-

chmod +x Etherean_config.sh

./Etherean_config.sh 


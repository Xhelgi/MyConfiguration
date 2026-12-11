{ config, lib, pkgs, ... }:

{

# ========================USERS========================
users.users.admin = {
	isNormalUser = true;
	extraGroups = [ "wheel" ];
};
users.users.yuki = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" ];
};
users.users.dev = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" "dialout" "plugdev" ];
};
users.users.game = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" ];
};


# ==========================APPS========================
# ------------------------Keys--------------------------
programs.gnupg.agent = {
	enable = true;
	enableSSHSupport = true;
};
services.avahi = {
    enable = true;
    nssmdns4 = true;
};

# ---------------------All-User-Apps--------------------
environment.systemPackages = with pkgs; [

	# GUI >>>>>>>>>>
		xst			# Console
		feh			# Background Picture
		rofi			# Apps Starter
		xmobar			# StatusBar
		ghc			# Haskell Compiler

		geany			# Notepad
		thunar			# File Manager
		libreoffice		# Office Pack
		rnote			# Graphical Sketcher
		krita			# Graphical Painter
		firefox			# Browser
		freecad			# FreeCAD CAD-IDE
	# <<<<<<<<<< GUI

	# SYSTEM >>>>>>>
		brightnessctl		# Brightness Controller
		sysstat			# iostat/mpstat/pidstat: CPU & Drive & Process stats
		pciutils		# Utils for PCIe analyse
		alsa-utils		# aplay/alsamixer\
		pulsemixer		# audio
    # <<<<<<< SYSTEM

	# TOOLS >>>>>>>>
		git			    # Git
		wget			# Network Access
		p7zip			# Archivarius
		bubblewrap		# Sandbox
		ripgrep			# Search in files (Telescope)
		fd			    # Search for files (Telescope)
		gnupg			# GPG-Keys
		openssh			# SSH-Keys
		pinentry-curses	# Ask for password (SSH & GPG)
		maim			# Screenshot
		xclip			# Clipboard
		checkstyle		# Checkstyle (KIT)
        lazygit
        kicad
	# <<<<<<<< TOOLS

	# BUILD >>>>>>>>
		gcc			# C compiler + linker
		gnumake			# make
		cmake			# build system for C/C++ crates
	# <<<<<<<< BUILD

	# RUST >>>>>>>>>
		rustc
		cargo
		rust-analyzer
		rustfmt
		clippy
	# <<<<<<<<< RUST

	# JAVA >>>>>>>>>
		jdk25
		jdt-language-server
		gradle
		maven
	# <<<<<<<<< JAVA

    # CTF >>>>>>>>>>
        (cutter.withPlugins (ps: [ ps.rz-ghidra]))
        rizin
        binutils
        binwalk
        strace
        fq
    # <<<<<<<<<< CTF
];
# -------------------Private-User-Apps-------------------
users.users.admin.packages = with pkgs; [
	keepassxc		# Password Manager
];

users.users.yuki.packages = with pkgs; [
	telegram-desktop	# Messenger
	discord			# Messenger
];

users.users.dev.packages = with pkgs; [ ];

users.users.game.packages = with pkgs; [
	bottles			# .exe runner
	steam
];

# ===> For Steam
hardware.graphics.enable32Bit = true;
hardware.steam-hardware.enable = true;
# For Steam <=== 

}

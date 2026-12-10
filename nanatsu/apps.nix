# apps.nix
{ config, lib, pkgs, ... }:

{

# ========================APPS========================
# ------------------------Keys--------------------------
programs.gnupg.agent = {
	enable = true;
	enableSSHSupport = true;
};

# -----------------------All-Apps-----------------------
environment.systemPackages = with pkgs; [

	# GUI >>>>>>>>>>
		xst			# Console
		feh			# Background Picture
		rofi			# Apps Starter
		xmobar			# StatusBar
		ghc			# Haskell Compiler

		obsidian		# Notes
		geany			# Notepad
		thunar			# File Manager
		libreoffice		# Office Pack
		rnote			# Graphical Sketcher
		krita			# Graphical Painter
		firefox			# Browser
		freecad			# FreeCAD CAD-IDE
	# <<<<<<<<<< GUI

	# COMMUNICATION >>>>>>>>>>
		telegram-desktop	# Messenger
		discord			# Messenger
	# <<<<<<<<<< COMMUNICATION

	# GAMES >>>>>>>>>>
		steam
		bottles			# .exe runner
	# <<<<<<<<<< GAMES

	# SYSTEM >>>>>>>
		sysstat			# iostat/mpstat/pidstat: CPU & Drive & Process stats
		pciutils		# Utils for PCIe analyse
		alsa-utils		# aplay/alsamixer
		pulsemixer		# audio
		ddcutil			# Monitor brightness (DDC/CI)
	# <<<<<<< SYSTEM

	# TOOLS >>>>>>>>
		git			# Git
		wget			# Network Access
		p7zip			# Archivarius
		bubblewrap		# Sandbox
		ripgrep			# Search in files (Telescope)
		fd			# Search for files (Telescope)
		gnupg			# GPG-Keys
		openssh			# SSH-Keys
		pinentry-curses		# Ask for password (SSH & GPG)
		maim			# Screenshot
		xclip			# Clipboard
		checkstyle		# Checkstyle (KIT)
		lazygit
		kicad
		keepassxc		# Password Manager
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
		(cutter.withPlugins (ps: [ ps.rz-ghidra ]))
		rizin
		binutils
		binwalk
		strace
		fq
	# <<<<<<<<<< CTF
];

# ===> For Steam
hardware.steam-hardware.enable = true;
# For Steam <===

}

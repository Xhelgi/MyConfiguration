# usersandapps.nix
{ config, lib, pkgs, ... }:

{
	
# ========================USERS========================
users.users.admin = {
	isNormalUser = true;
	extraGroups = [ "wheel" ];
};
users.users.yuki = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" "audio" "sound" ];
};
users.users.dev = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" "dialout" "plugdev" "audio" "sound" ];
};
users.users.game = {
	isNormalUser = true;
	extraGroups = [ "it" "networkmanager" ];
};


# ==========================APPS========================
# ------------------------Editor------------------------
programs.neovim = {
	enable = true;
	viAlias = true;
};

environment.variables = {
	EDITOR = "emacs -nw";
	VISUAL = "emacs -nw";
};

# ---------------------All-User-Apps--------------------
environment.systemPackages = 
with pkgs; [
	
	# GUI >>>>>>>>>>
		xst			# Console
		feh			# Background Picture
		rofi			# Apps Starter
		xmobar			# StatusBar
		ghc			# Haskell Compilator
		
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
	# <<<<<<< SYSTEM
		
		
	# TOOLS >>>>>>>>
		emacs-nox		# Editor / Best OS
		git			# Git
		wget			# Network Access
		p7zip			# Archivarius
		bubblewrap		# Sandbox
		ripgrep			# Search in files (Emacs, nvim Telescope)
		fd			# Search for files (nvim Telescope)
	# <<<<<<<< TOOLS	

	# EMACS HELPERS >>>>>>>>
		emacsPackages.company
		((emacsPackagesFor emacs-nox).emacsWithPackages (epkgs: [
			epkgs.treesit-grammars.with-all-grammars
		]))
	# <<<<<<<< EMACS HELPERS
	
	# BUILD >>>>>>>>
		gcc			# C compiler + linker (for Rust, Treesitter)
		gnumake			# make
		cmake			# build system for C/C++ crates
	# <<<<<<<< BUILD
	
	
	# RUST >>>>>>>>>
		rustc			# Biba-Boba
		cargo			# Biba-Boba
		rust-analyzer		# Biba-Boba
		rustfmt			# Biba-Boba
		clippy			# Biba-Boba
	# <<<<<<<<< RUST

	# JAVA >>>>>>>>>
		jdk			# Biba-Boba
		jdt-language-server	# Biba-Boba
		gradle			# Biba-Boba
	# <<<<<<<<< JAVA
];


# -------------------Private-User-Apps-------------------
# =================== ADMIN >>>>>>>>>>>>>>>>>>>>>>>>
users.users.admin.packages = with pkgs; [
	keepassxc	     	  	# Password Manager
  
];

# =================== YUKI  >>>>>>>>>>>>>>>>>>>>>>>>
users.users.yuki.packages = with pkgs; [
	telegram-desktop    	       # Messenger
	discord			       # Messenger
];

# =================== DEV   >>>>>>>>>>>>>>>>>>>>>>>>
users.users.dev.packages = with pkgs; [ ];

# =================== GAME  >>>>>>>>>>>>>>>>>>>>>>>>
users.users.game.packages = with pkgs; [
	bottles				# .exe runner 
];

}

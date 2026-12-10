# global.nix
{ config, lib, pkgs, ... }:

{

# ====================DEVICE-SETTINGS==================
time.timeZone = "Europe/Berlin";
i18n.defaultLocale = "en_US.UTF-8";
nixpkgs.config.allowUnfree = true;  
boot.loader.systemd-boot.enable = true;
boot.loader.efi.canTouchEfiVariables = true;

# --------------- NETWORK >>>>>>
networking.hostName = "yutikor";
networking.networkmanager.enable = true;

# --------------- BLUETOOTH >>>>
hardware.bluetooth.enable = true;
hardware.bluetooth.powerOnBoot = false;
services.blueman.enable = true;

# --------------- AUDIO >>>>>>>>
services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; 
    pulse.enable = true;      
    jack.enable = true;       
    
    wireplumber.enable = true;
};
security.rtkit.enable = true;


# ======================FEATURES========================
nix.settings.experimental-features = [ "nix-command" "flakes" ];


# ==================BLOCK-VIDEOCARD===================
boot.blacklistedKernelModules = [
	"nouveau"
	"nvidia"
	"nvidia_drm"
	"nvidia_modeset"
	"nvidia_uvm"
	"nvidiafb"
];
boot.kernelParams = [
	"module_blacklist=nouveau,nvidia"
	"i915.enable_psr=0"
	"i915.enable_fbc=0"
	"i915.modeset=1"
	"i915.force_probe=*"
	];
environment.variables = {
	"LIBGL_ALWAYS_SOFTWARE" = "1";
	"GALLIUM_DRIVER" = "llvmpipe";
};
hardware.graphics.enable = true;


# ========================FONTS=========================
fonts.packages = with pkgs; [
	jetbrains-mono			# "JetBrains Mono" (xst)
	nerd-fonts.jetbrains-mono
	nerd-fonts.fira-code
	noto-fonts
	noto-fonts-color-emoji
];


# =====================RUST-RULES=======================
services.udev.packages = [
	pkgs.probe-rs-tools
	pkgs.openocd
];


}

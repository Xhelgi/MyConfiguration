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
networking.hostName = "nanatsu";
networking.networkmanager.enable = true;

# --------------- BLUETOOTH >>>>
hardware.bluetooth.enable = true;
hardware.bluetooth.powerOnBoot = true;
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


# =================AMD-CPU-AND-GPU=====================
# Прошивки (нужны и для amdgpu, и для микрокода CPU)
hardware.enableRedistributableFirmware = true;
hardware.cpu.amd.updateMicrocode = true;

# Драйвер встроенной графики: ранняя загрузка + Xorg
boot.initrd.kernelModules = [ "amdgpu" ];
services.xserver.videoDrivers = [ "amdgpu" ];

# Mesa (OpenGL/Vulkan RADV), 32-бит нужен для Steam/Wine
hardware.graphics = {
	enable = true;
	enable32Bit = true;
};

# I2C для ddcutil (яркость монитора)
hardware.i2c.enable = true;

# Максимальная производительность CPU
powerManagement.cpuFreqGovernor = "performance";


# ========================FONTS=========================
fonts.packages = with pkgs; [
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

# energy_use.nix
{ config, lib, pkgs, ... }:

{
	
services.udev.extraRules = ''
	ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{remove}="1"
'';

boot.extraModprobeConfig = ''
	options snd_hda_intel power_save=1 power_save_controller=Y
'';
	
services.power-profiles-daemon.enable = false;

services.tlp = {
	enable = true;
	settings = {
		CPU_SCALING_GOVERNOR_ON_AC = "powersave";
		CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
		CPU_BOOST_ON_AC = 1;
		PLATFORM_PROFILE_ON_AC = "balanced";

		CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
		CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
		CPU_BOOST_ON_BAT = 0;
		PLATFORM_PROFILE_ON_BAT = "low-power";

		USB_AUTOSUSPEND = 1;
	};
};
	
systemd.tmpfiles.rules = [
	"w /sys/class/graphics/fbcon/cursor_blink - - - - 0"
];

boot.kernelParams = [
	"nmi_watchdog=0"
	"consoleblank=60" 
	"intel_idle.max_cstate=9"
];

}

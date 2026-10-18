# aliases.nix
{ config, lib, pkgs, ... }:

{
	
environment.shellAliases = {
		
	# ============================== Power Settings
	power-max = "sudo tlp ac && echo 'Режим производительности ВКЛ'";
	power-save = "sudo tlp bat && echo 'Режим экономии ВКЛ'";
	power-stat = "cat /sys/firmware/acpi/platform_profile && cat /sys/class/power_supply/BAT0/power_now";
		
	# ============================== Start GUI
	sx = "gui";
		
	# ============================== Brightness Control
	up = "brightnessctl set +10%";
	dn = "brightnessctl set 10%-";
	
};

}

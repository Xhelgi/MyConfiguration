# aliases.nix
{ config, lib, pkgs, ... }:

{
	
environment.shellAliases = {
		
	# ============================== Power Settings
	pmax = "sudo tlp ac && echo 'Режим производительности ВКЛ'";
	pmin = "sudo tlp bat && echo 'Режим экономии ВКЛ'";
	pstat = "cat /sys/firmware/acpi/platform_profile && cat /sys/class/power_supply/BAT0/power_now";
		
	# ============================== Start GUI
	sx = "gui";
		
	# ============================== Brightness Control
	lup = "brightnessctl set +10%";
	ldn = "brightnessctl set 10%-";
		
	# ============================== Audio Control
	aup = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
	adn = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
	amute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
	mix = "pulsemixer";
};

}

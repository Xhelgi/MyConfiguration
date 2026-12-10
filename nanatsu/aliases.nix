# aliases.nix
{ config, lib, pkgs, ... }:

{

environment.shellAliases = {

	# ============================== Brightness Control (монитор по DDC/CI)
	lup = "ddcutil setvcp 10 + 10";
	ldn = "ddcutil setvcp 10 - 10";

	# ============================== Audio Control
	aup = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
	adn = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
	amute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
	mix = "pulsemixer";
};

}

# users.nix
{ config, lib, pkgs, ... }:

{

# ========================USERS========================
users.groups.plugdev = { };

users.users.biscuit = {
	isNormalUser = true;
	initialPassword = "qweasd";	# сменить после первого входа: passwd
	extraGroups = [
		"wheel"
		"networkmanager"
		"video"
		"audio"
		"dialout"
		"plugdev"
		"i2c"
	];
};

}

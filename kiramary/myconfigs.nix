# myconfigs.nix
{ config, lib, pkgs, ... }:

let
	initEnv = pkgs.writeShellScript "init-env" ''
		export PATH=${pkgs.coreutils}/bin:$PATH
		mkdir -p "$HOME/.config/nix" "$HOME/.local/share" "$HOME/.local/state/bash"
		${lib.concatStrings (lib.mapAttrsToList (name: f: ''
			[ -f "$HOME/.config/nix/${name}" ] || install -m ${f.mode} ${f.src} "$HOME/.config/nix/${name}"
		'') config.my.defaultConfigs)}
	'';
in
{
  
options.my = {
    defaultConfigs = lib.mkOption {
		description = "Файлы, которые копируются в ~/.config/nix, если их там ещё нет.";
		default = { };
		type = lib.types.attrsOf (lib.types.submodule {
			options = {
				src  = lib.mkOption { type = lib.types.package; };
				mode = lib.mkOption { type = lib.types.str; default = "644"; };
			};
		});
    };
    
    initEnv = lib.mkOption {
		description = "Скрипт, создающий каталоги и дефолтные конфиги.";
		type = lib.types.package;
		internal = true;
		readOnly = true;
    };

};

config = {
    my.initEnv = initEnv;

    systemd.user.tmpfiles.rules = [
		"d %h/.local/share      0755 - - -"
		"d %h/.local/state/bash 0755 - - -"
    ];

    environment.sessionVariables = rec {
		XDG_CONFIG_HOME = "$HOME/.config";
		XDG_CACHE_HOME  = "$HOME/.cache";
		XDG_DATA_HOME   = "$HOME/.local/share";
		XDG_STATE_HOME  = "$HOME/.local/state";

		RUSTUP_HOME     = "${XDG_DATA_HOME}/rustup";
		CARGO_HOME      = "${XDG_DATA_HOME}/cargo";
		GOPATH          = "${XDG_DATA_HOME}/go";
		HISTFILE        = "${XDG_STATE_HOME}/bash/history";
		WGETRC          = "${XDG_CONFIG_HOME}/wgetrc";
    };
};

}

# myconfigs.nix
{ config, lib, pkgs, ... }:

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
};

config = {
    # Каталоги + копирование дефолтных конфигов при старте пользовательской сессии
    # (тип "C" копирует файл только если его ещё нет, т.е. твои правки не затираются)
    systemd.user.tmpfiles.rules =
		[
			"d %h/.config/nix       0755 - - -"
			"d %h/.local/share      0755 - - -"
			"d %h/.local/state/bash 0755 - - -"
		]
		++ lib.mapAttrsToList
			(name: f: "C %h/.config/nix/${name} 0${f.mode} - - - ${f.src}")
			config.my.defaultConfigs;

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

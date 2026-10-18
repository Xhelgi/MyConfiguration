# myconfigs.nix
{ config, lib, pkgs, ... }:

let

	defaultWaifuConf = pkgs.writeText "default-waifu.conf" ''
		# Каталог с картинками
		WAIFU_DIR="$HOME/pics/waifu"

		# Статичная картинка для `waifu`: имя файла в WAIFU_DIR или "random"
		STATIC="main.png"

		# Анимация для `waifu anim` (Win, затем W): имя файла или "random" (случайный gif)
		ANIM="anim.gif"

		SIZE="34x17"       # размер статичной картинки в клетках, ширина x высота
		ANIM_SIZE=""       # пусто = на всё окно, или например "60x30"
		SYMBOLS="half"     # half, а если мусор вместо ▀▄, то ascii
		COLORS="16"
		AUTO=0             # 1 = показывать при входе (команда `waifu auto`)
	'';

	initEnv = pkgs.writeShellScript "init-env" ''
		export PATH=${pkgs.coreutils}/bin:$PATH
		mkdir -p "$HOME/.config/nix" "$HOME/.local/share" "$HOME/.local/state/bash"
		${lib.concatStrings (lib.mapAttrsToList (name: f: ''
			[ -f "$HOME/.config/nix/${name}" ] || install -m ${f.mode} ${f.src} "$HOME/.config/nix/${name}"
		'') config.my.defaultConfigs)}
	'';

	waifu = pkgs.writeShellScriptBin "waifu" ''
		export PATH=${pkgs.lib.makeBinPath (with pkgs; [
			coreutils findutils gawk gnused chafa fastfetch
		])}:$PATH

		${initEnv}
		mkdir -p "$HOME/pics/waifu"
		conf="$HOME/.config/nix/waifu.conf"
		. "$conf"

		# pick <имя или random> <regex для find>
		pick() {
			if [ "$1" = random ]; then
				find "$WAIFU_DIR" -maxdepth 1 -type f -iregex "$2" | shuf -n1
			else
				echo "$WAIFU_DIR/$1"
			fi
		}

		show() {
			img="$1"
			[ -z "$img" ] && img=$(pick "$STATIC" '.*\.\(png\|jpg\|jpeg\|webp\)')
			if [ ! -f "$img" ]; then
				echo "waifu: нет картинки: $img (правь $conf)" >&2
				exit 1
			fi
			cache="$HOME/.cache/waifu.ans"
			chafa -f symbols --symbols="$SYMBOLS" --colors="$COLORS" -s "$SIZE" "$img" > "$cache"
			h=$(wc -l < "$cache")
			w=$(sed 's/\x1b\[[0-9;]*[A-Za-z]//g' "$cache" | LC_ALL=C.UTF-8 awk '{ if (length($0) > w) w = length($0) } END { print w }')
			fastfetch --logo "$cache" --logo-type file-raw --logo-width "$w" --logo-height "$h"
		}

		anim() {
			img="$1"
			[ -z "$img" ] && img=$(pick "$ANIM" '.*\.gif')
			if [ ! -f "$img" ]; then
				echo "waifu: нет анимации: $img (правь $conf)" >&2
				sleep 5
				exit 1
			fi
			chafa -f symbols --symbols="$SYMBOLS" --colors="$COLORS" \
				''${ANIM_SIZE:+-s $ANIM_SIZE} --center on --animate on -d 999999 "$img"
		}

		mode="''${1:-show}"
			[ $# -gt 0 ] && shift
			case "$mode" in
				show) show "$@" ;;
				anim) anim "$@" ;;
				auto) [ "$AUTO" = 1 ] && show ;;
			*)    echo "usage: waifu [show|anim|auto] [файл]" >&2; exit 1 ;;
			esac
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
    my.defaultConfigs."waifu.conf".src = defaultWaifuConf;
    environment.systemPackages = [ waifu pkgs.chafa pkgs.fastfetch ];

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

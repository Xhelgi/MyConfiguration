# gui.nix
{ config, lib, pkgs, ... }:

let
	defaultXmonadHs = pkgs.writeText "default-xmonad.hs" ''
		import XMonad
		import XMonad.Hooks.DynamicLog
		import XMonad.Hooks.ManageDocks
		import XMonad.Util.Run(spawnPipe)
		import XMonad.Util.EZConfig(additionalKeys)
		import XMonad.Layout.Spacing
		import XMonad.Layout.NoBorders (smartBorders)
		import XMonad.Util.SpawnOnce (spawnOnce)
		import System.IO
		import Data.Bits ((.|.))

		myBorderWidth = 2
		mySpacing = spacingRaw True (Border 5 5 5 5) True (Border 5 5 5 5) True
		myLayout  = avoidStruts $ smartBorders $ mySpacing $ layoutHook def

		main = do
			xmproc <- spawnPipe "xmobar ~/.config/nix/xmobarrc"
			xmonad $ docks def
				{ modMask            = mod4Mask
				, terminal           = "xst"
				, layoutHook         = myLayout
				, borderWidth        = myBorderWidth
				, normalBorderColor  = "#282c34"
				, focusedBorderColor = "#61afef"
				, startupHook        = do
					spawnOnce "xrdb -merge ~/.config/nix/xresources"
					spawnOnce "~/.config/nix/xprofile"
				, logHook            = dynamicLogWithPP xmobarPP
					{ ppOutput  = hPutStrLn xmproc
					, ppTitle   = xmobarColor "#98c379" "" . shorten 50
					, ppCurrent = xmobarColor "#61afef" "" . wrap "[" "]"
					}
				} `additionalKeys`
				[ ((mod4Mask, xK_p), spawn "rofi -show drun -config ~/.config/nix/rofi.rasi")
				-- звук: Mod + [ / ]
				, ((mod4Mask, xK_bracketright), spawn "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
				, ((mod4Mask, xK_bracketleft),  spawn "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
				-- яркость монитора: Mod + { / }  (т.е. Mod+Shift+[ / ])
				, ((mod4Mask .|. shiftMask, xK_bracketright), spawn "ddcutil setvcp 10 + 10")
				, ((mod4Mask .|. shiftMask, xK_bracketleft),  spawn "ddcutil setvcp 10 - 10")
				]
	'';

	defaultXresources = pkgs.writeText "default-Xresources" ''
		*background: #1e1e2e
		*foreground: #cdd6f4
		*color0:     #45475a
		*color1:     #f38ba8
		*color2:     #a6e3a1
	    font:        JetBrains Mono:size=14:antialias=true
    '';

	defaultXmobarrc = pkgs.writeText "default-xmobarrc" ''
		Config { font = "xft:Sans-10"
			, bgColor = "#1e1e2e"
			, fgColor = "#cdd6f4"
			, position = Top
			, commands = [ Run Date "%a %b %_d %Y %H:%M" "date" 600
				, Run StdinReader
            ]
			, sepChar = "%"
			, alignSep = "}{"
			, template = "%StdinReader% }{ %date% "
			}
	'';

	defaultRofi = pkgs.writeText "default-rofi.rasi" ''
		configuration {
		    modi: "drun,run";
		    show-icons: true;
		    font: "JetBrainsMono Nerd Font 12";
		    display-drun: "🚀 Apps";
		}

		@theme "/dev/null"

		* {
		    bg: #282c34;
		    fg: #abb2bf;
		    accent: #61afef;
		    background-color: @bg;
		    text-color: @fg;
		    border-color: @accent;
		}

		window {
		    width: 30%;
		    padding: 20px;
		    border: 2px;
		    border-radius: 12px;
		}

		prompt {
		    text-color: @accent;
		    padding: 0px 10px 0px 0px;
		}

		entry {
		    placeholder: "Search...";
		}

		listview {
		    lines: 8;
		    margin: 10px 0px 0px 0px;
		}

		element {
		    padding: 5px;
		    border-radius: 5px;
		}

		element selected {
		    background-color: @accent;
		    text-color: @bg;
		}
	'';

	defaultAutostart = pkgs.writeScript "default-autostart" ''
		#!/bin/sh
		xsetroot -solid "#1e1e2e"
        feh --bg-scale --randomize ~/2_temp/wallpapers/
    '';
in
{

services.xserver = {
	enable = true;

	windowManager.xmonad = {
		enable = true;
		enableContribAndExtras = true;
		extraPackages = haskellPackages: [
			haskellPackages.xmobar
		];
	};

	xkb.layout = "us,ru";
	xkb.options = "grp:alt_shift_toggle";
};

# ===================== LOGIN SCREEN =====================
# ly — TUI-логин с анимацией огня (doom).
# Другие анимации: "matrix", "colormix", "gameoflife".
services.displayManager.ly = {
	enable = true;
	settings = {
		animation = "doom";
        animation_frame_delay = 80;
		clock = "%a %d.%m.%Y  %H:%M";
	};
};
services.displayManager.defaultSession = "none+xmonad";
services.displayManager.logToJournal = true;

# Дефолтные конфиги копируются в ~/.config/nix при первом входе (если их нет)
my.defaultConfigs = {
    "xmonad.hs".src  = defaultXmonadHs;
    "xresources".src = defaultXresources;
    "xmobarrc".src   = defaultXmobarrc;
    "rofi.rasi".src  = defaultRofi;
    "xprofile"       = { src = defaultAutostart; mode = "755"; };
};

# xmonad ищет конфиг в ~/.config/xmonad/xmonad.hs -> ссылка на ~/.config/nix/xmonad.hs
systemd.user.tmpfiles.rules = [
	"d %h/.cache/X11 0755 - - -"
	"d %h/.config/xmonad 0755 - - -"
	"L %h/.config/xmonad/xmonad.hs - - - - %h/.config/nix/xmonad.hs"
];
environment.sessionVariables.XCOMPOSECACHE = "$HOME/.cache/X11/compose";

}

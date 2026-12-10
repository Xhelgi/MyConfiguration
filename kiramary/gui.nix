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
				[ ((mod4Mask, xK_p), spawn "rofi -show drun -show-icons") ]
	'';

	defaultXresources = pkgs.writeText "default-Xresources" ''
		*background: #1e1e2e
		*foreground: #cdd6f4
		*color0:     #45475a
		*color1:     #f38ba8
		*color2:     #a6e3a1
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

	defaultAutostart = pkgs.writeScript "default-autostart" ''
		#!/bin/sh
		xsetroot -solid "#1e1e2e"
	'';

	startXmonad = pkgs.writeShellScriptBin "gui" ''
		export PATH=${pkgs.coreutils}/bin:$PATH
		${config.my.initEnv}
		mkdir -p "$HOME/.config/xmonad" "$HOME/.cache/X11"
		ln -sf "$HOME/.config/nix/xmonad.hs" "$HOME/.config/xmonad/xmonad.hs"
		exec xinit ${pkgs.xmonad-with-packages.override {
			packages = p: [ p.xmonad-contrib ];
		}}/bin/xmonad -- :0 vt$XDG_VTNR
	'';
in
{

services.xserver = {
	enable = true;
	deviceSection = ''
		Option "AccelMethod" "none"
	'';
	windowManager.xmonad = {
		enable = true;
		enableContribAndExtras = true;
		extraPackages = haskellPackages: [
			haskellPackages.xmobar
		];
	};
	
	xkb.layout = "us,ru";
	xkb.options = "grp:alt_shift_toggle";
  
	displayManager.lightdm.enable = false;
	displayManager.startx.enable = true;
};

services.displayManager.logToJournal = true;

environment.systemPackages = [ startXmonad pkgs.xinit ];

my.defaultConfigs = {
    "xmonad.hs".src  = defaultXmonadHs;
    "xresources".src = defaultXresources;
    "xmobarrc".src   = defaultXmobarrc;
    "xprofile"       = { src = defaultAutostart; mode = "755"; };
};

systemd.user.tmpfiles.rules = [ "d %h/.cache/X11 0755 - - -" ];
environment.sessionVariables.XCOMPOSECACHE = "$HOME/.cache/X11/compose";

}

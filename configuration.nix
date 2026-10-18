# configuration.nix
{ config, lib, pkgs, ... }:

{
# =====================GLOBAL=========================
imports =
  [
    ./hardware-configuration.nix
    ./global.nix
    ./secure.nix
    ./usersandapps.nix
    ./myconfigs.nix
    ./terminal.nix
    ./aliases.nix
    ./energy_use.nix
    ./gui.nix
  ];
  
# =======================================================
system.stateVersion = "26.05";
# =======================================================
}


{ config, lib, pkgs, ... }:

{
# =====================GLOBAL=========================
imports =
  [
    ./hardware-configuration.nix
    ./global.nix
    ./secure.nix
    ./users.nix
    ./apps.nix
    ./myconfigs.nix
    ./terminal.nix
    ./nvim.nix
    ./aliases.nix
    ./gui.nix
  ];

# =======================================================
system.stateVersion = "26.05";
# =======================================================
}

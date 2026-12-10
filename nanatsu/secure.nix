# secure.nix
{ config, lib, pkgs, ... }:

{

# =======================NETWORK=======================
# Фаэрвол — стандартный для NixOS (включён по умолчанию, входящие закрыты).
# Здесь потом настраивается доступ из локальной сети, например:
#
# networking.firewall.allowedTCPPorts = [ 22 ];
# networking.firewall.allowedTCPPortRanges = [ { from = 8000; to = 8100; } ];
# networking.firewall.interfaces."enp5s0".allowedTCPPorts = [ 22 ];

}

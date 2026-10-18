# secure.nix
{ config, lib, pkgs, ... }:

{

# =======================NETWORK=======================
users.groups.it = {
	gid = 993;	
};

networking.nftables = {
	enable = false;
	ruleset = ''
		table inet filter {
			chain input {
				type filter hook input priority 0; policy drop;
				iifname "lo" accept
				ct state { established, related } accept
			}
			chain output {
				type filter hook output priority 0; policy drop;
				oifname "lo" accept
				ct state { established, related } accept
  
				udp dport 53 accept
				tcp dport 53 accept
				udp dport { 67, 68 } accept
  
				meta skgid { 993, 0, "nixbld" } accept
			}
		}
	'';
};
systemd.services.nix-daemon.serviceConfig.SupplementaryGroups = [ "it" ];



# =================== DIRs-SECURITY =====================
systemd.tmpfiles.rules = [
  "d /home/admin 0700 admin users"
  "d /home/yuki 0700 yuki users"
  "d /home/dev 0700 dev users"
  "d /home/game 0700 game users"
];

}

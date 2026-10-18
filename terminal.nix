# terminal.nix
{ config, lib, pkgs, ... }:

{
	
console = {
	useXkbConfig = true;
    packages = [ pkgs.terminus_font ];
	font = "ter-v24n";
	colors = [
		"1e1e2e" # 0
		"f38ba8" # 1
		"a6e3a1" # 2
		"f9e2af" # 3
		"89b4fa" # 4
		"313244" # 5
		"94e2d5" # 6
		"bac2de" # 7
		"585b70" # 8
		"f38ba8" # 9
		"a6e3a1" # 10
		"f9e2af" # 11
		"89b4fa" # 12
		"f5c2e7" # 13
		"94e2d5" # 14
		"cdd6f4" # 15
		];
};

systemd.services.win-key-prefix = {
	description = "Map Super keys to F20 on the Linux console";
	wantedBy = [ "multi-user.target" ];
	after = [ "systemd-vconsole-setup.service" ];
	serviceConfig = {
		Type = "oneshot";
		RemainAfterExit = true;
	};
	script = ''
		printf 'keycode 125 = F20\nkeycode 126 = F20\n' | ${pkgs.kbd}/bin/loadkeys -
	'';
};

programs.tmux = {
	enable = true;
	clock24 = true;
	keyMode = "emacs";
	terminal = "screen-256color";
	escapeTime = 0;
	baseIndex = 1;
	historyLimit = 20000;
		
	extraConfig = 
		let
			mkBarScript = name: text: pkgs.writeShellScript "tmux-bar-${name}" ''
				export PATH=${pkgs.lib.makeBinPath (with pkgs; [
					coreutils gawk gnused gnugrep iproute2 iw bluez util-linux iputils
				])}:/run/wrappers/bin:$PATH
				${text}
			'';
			info = mkBarScript "info" ''
				row() { printf '\033[34m%-5s\033[0m %s\n' "$1" "$2"; }
				row TIME "$(date '+%H:%M:%S  %d.%m.%Y')"
					b=$(ls -d /sys/class/power_supply/BAT* | head -n1)
				pn=$(cat "$b/power_now" 2>/dev/null)
				[ -z "$pn" ] && pn=$(awk -v c="$(cat "$b/current_now")" -v v="$(cat "$b/voltage_now")" 'BEGIN { printf "%d", c * v / 1000000 }')
				row BAT "$(cat "$b/capacity")% $(cat "$b/status"), $(awk -v p="$pn" 'BEGIN { printf "%.1f", p / 1000000 }') W"
					row CPU "$(awk '{ s += $1; n++ } END { printf "%d MHz avg, load ", s / n / 1000 }' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq)$(cut -d' ' -f1-3 /proc/loadavg)"
					dev=$(ip -o route get 1.1.1.1 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
				if [ -z "$dev" ]; then
					row NET down
				else
					ms=$(ping -n -c1 -W1 1.1.1.1 2>/dev/null | sed -n 's/.*time=\([0-9.]*\).*/\1/p')
					wifi=""
					if [ -d "/sys/class/net/$dev/wireless" ]; then
						l=$(iw dev "$dev" link)
						wifi="$(printf '%s\n' "$l" | awk -F': ' '/SSID/ { print $2; exit }') $(printf '%s\n' "$l" | awk '/signal:/ { print $2 " dBm" }') "
					fi
					row NET "$dev $wifi ping ''${ms:-none} ms"
				fi
				if timeout 1 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
					row BT "on: $(timeout 1 bluetoothctl devices Connected 2>/dev/null | cut -d' ' -f3- | paste -sd, -)"
				else
					row BT off
				fi
				printf '\n\033[90many key to close\033[0m'
				read -rsn1 _
			'';

			workspaces = "#{S:#{?session_attached,#[bg=colour4]#[fg=colour0]#[bold] #S #[default],#[fg=colour7] #S #[default]}}";
			windows = "#{W:#[fg=colour7] #I:#W ,#[bg=colour6]#[fg=colour0]#[bold] #I:#W#{?window_zoomed_flag, Z,} #[default]}";

			row0 = "#[align=left]${workspaces}#[fg=colour8]|${windows}#[align=right]#[fg=colour6]%H:%M #[fg=colour8]|#[fg=colour4] %d.%m ";
		in ''
			set -s user-keys[0] "\033[34~"
			set -g prefix User0
	
			set -g status on
			set -g status-interval 0
			set -g status-position bottom
			set -g status-style "bg=colour5,fg=colour7"
			set -g status-format[0] "${row0}"

			set -g mouse off
			bind i display-popup -E -w 56 -h 10 "${info}"

			bind c command-prompt -p "window name:" "new-window -n '%%'"
			bind W new-window -n waifu 'waifu anim'
		'';
};

programs.starship = {
	enable = true;
	settings = {
		add_newline = true;
		format = "[.-< ](white)$username$hostname[ >-< ](white)$directory[ >-< ](white)$time([ >-<](white)$jobs$cmd_duration$status)[ >](white)$line_break[`--](white)$character";

		username = {
			style_user = "bold blue";
			style_root = "bold red";
			format = "[$user]($style)";
			show_always = true;
		};

		hostname = {
			ssh_only = true;
			format = "[@$hostname]($style)";
			style = "bold bright-purple";
		};

		directory = {
			style = "bold cyan";
			truncation_length = 2;
			truncate_to_repo = false;
			truncation_symbol = ".../";
			read_only = " ro";
			read_only_style = "red";
			format = "[$path]($style)[$read_only]($read_only_style)";
		};

		time = {
			disabled = false;
			time_format = "%H:%M";
			format = "[$time]($style)";
			style = "bright-black";
		};

		jobs = {
			symbol = "";
			number_threshold = 1;
			format = "[ $number bg]($style)";
			style = "bold yellow";
		};

		cmd_duration = {
			min_time = 2000;
			format = "[ $duration]($style)";
			style = "yellow";
		};

		status = {
			disabled = false;
			map_symbol = true;
			format = "[ $symbol$status]($style)";
			style = "bold red";
			symbol = "x_x ";
			not_found_symbol = "?_? ";
			not_executable_symbol = "-_- ";
			sigint_symbol = "^C ";
			signal_symbol = "SIG ";
		};

		character = {
			success_symbol = "[>](bold green)";
			error_symbol = "[>](bold red)";
		};
	};
};

programs.bash.interactiveShellInit = ''
	if [ -z "$DISPLAY" ] && [ -z "$TMUX" ] && [ "$TERM" = "linux" ] && [ "$(tty)" = "/dev/tty1" ]; then
		exec tmux new-session -A -s main
	fi
	if [ -n "$TMUX" ] && [ -z "$WAIFU_SHOWN" ] && [ "$(tmux display -p '#{window_index}')" = "1" ]; then
		export WAIFU_SHOWN=1
		waifu auto
	fi
'';

}

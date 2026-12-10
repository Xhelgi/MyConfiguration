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

}

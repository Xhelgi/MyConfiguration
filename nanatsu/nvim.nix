{ config, lib, pkgs, ... }:

let
	initLua = pkgs.writeText "system-init.lua" ''
		vim.g.mapleader = " "

		local o = vim.opt
		o.number = true
		o.relativenumber = true
		o.expandtab = true
		o.shiftwidth = 4
		o.tabstop = 4
		o.smartindent = true
		o.ignorecase = true
		o.smartcase = true
		o.undofile = true
		o.signcolumn = "yes"
		o.scrolloff = 5
		o.completeopt = { "menu", "menuone", "noselect" }

		-- В чистом TTY нет truecolor
		if vim.env.DISPLAY == nil then
			o.termguicolors = false
		end

		-- Treesitter
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
		})

		-- LSP
		vim.lsp.enable({ "rust_analyzer", "jdtls", "nil_ls" })

		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(ev)
				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if client and client:supports_method("textDocument/completion") then
					vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
				end
				vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf })
			end,
		})

		-- Клавиши
		local map = vim.keymap.set
		local tb = require("telescope.builtin")
		map("n", "<leader>ff", tb.find_files)
		map("n", "<leader>fg", tb.live_grep)
		map("n", "<leader>fb", tb.buffers)
		map("n", "<leader>e", "<cmd>Explore<cr>")
		map("n", "<leader>d", vim.diagnostic.open_float)
		map("n", "<Esc>", "<cmd>nohlsearch<cr>")

		-- Личные настройки поверх системных
		local user = vim.fn.stdpath("config") .. "/init.lua"
		if vim.uv.fs_stat(user) then
			dofile(user)
		end
	'';
in
{

programs.neovim = {
	enable = true;
	viAlias = true;
	vimAlias = true;

	configure = {
		customRC = "luafile ${initLua}";
		packages.system.start = with pkgs.vimPlugins; [
			nvim-treesitter.withAllGrammars
			nvim-lspconfig
			plenary-nvim
			telescope-nvim
		];
	};
};

environment.variables = {
	EDITOR = "nvim";
	VISUAL = "nvim";
};

environment.systemPackages = with pkgs; [
	nil			# Nix LSP
];

}

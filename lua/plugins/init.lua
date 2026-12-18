local func = require("vim.func")
return {
	{
		"stevearc/conform.nvim",
		ft = require("configs.conform").ft,
		opts = require("configs.conform").opts,
	},
	{
		"williamboman/mason.nvim",
		opts = {
			ensure_installed = {
				"cline",
				"cmake-language-server",
				"css-lsp",
				"gopls",
				"html-lsp",
				"lua-language-server",
				"prettier",
				"protolint",
				"python-lsp-server",
				"shfmt",
				"stylua",
				"tsc",
				"vue-language-server",
				"yapf",
				"emmet-ls",
				"tailwindcss-language-server",
			},
		},
	},
	{
		"kylechui/nvim-surround",
		version = "*", -- Use for stability; omit to use `main` branch for the latest features
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup({})
		end,
	},
	{
		"iamcco/markdown-preview.nvim",
		ft = { "markdown" },
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = function()
			vim.fn["mkdp#util#install"]()
		end,
		config = function()
			vim.g.mkdp_filetypes = { "markdown" }
			vim.api.nvim_create_autocmd({ "FileType" }, {
				pattern = { "markdown" },
				callback = function()
					vim.api.nvim_buf_set_keymap(0, "n", "<F12>", "<cmd>MarkdownPreview<CR>", { nowait = true })
				end,
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		event = "User FilePost",
		dependencies = {
			{
				"SmiteshP/nvim-navic",
				opts = function()
					return {
						icons = { enabled = true },
						highlight = true,
						lsp = {
							auto_attach = true,
						},
					}
				end,
			},
			"b0o/schemastore.nvim",
		},
		config = function()
			require("configs.lspconfig").setup()
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter",
		dependencies = {
			{
				"LiadOz/nvim-dap-repl-highlights",
				opts = { highlight = { enable = true } },
			},
		},
		opts = require("configs.treesitter"),
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		lazy = false,
		config = function()
			require("configs.textobjects")
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		event = { "LspAttach" },
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
			{ "Marskey/telescope-sg" },
			{ "nvim-telescope/telescope-live-grep-args.nvim" },
			{ "debugloop/telescope-undo.nvim" },
		},
		keys = {
			{ "<leader>fu", "<cmd>Telescope undo<CR>", desc = "open telescope undo extensions" },
		},
		opts = function()
			return require("configs.telescope")
		end,
	},
	{
		"lukas-reineke/indent-blankline.nvim",
		config = function()
			require("configs.ibl")
		end,
	},
	{
		"smoka7/hop.nvim",
		keys = {
			{ "gl", "<cmd>HopLine<cr>", desc = "easy move", mode = { "n", "v", "x" } },
			{ "\\", "<cmd>HopChar1<cr>", desc = "global j", mode = { "n", "v", "x" } },
		},
		config = function()
			require("hop").setup({ keys = "etovxqpdygfblzhckisuran" })
		end,
	},
	{
		"mfussenegger/nvim-dap",
		ft = function()
			return require("configs.dapconfig").filetypes()
		end,
		config = function()
			require("configs.dapconfig").setup()
		end,
		dependencies = {
			{
				"rcarriga/nvim-dap-ui",
				config = function()
					require("configs.dapuiconfig").setup()
				end,
			},
			"nvim-neotest/nvim-nio",
			{
				"theHamsta/nvim-dap-virtual-text",
				config = function()
					require("nvim-dap-virtual-text").setup()
				end,
			},
		},
	},
	{
		"echasnovski/mini.cursorword",
		event = "VeryLazy",
		version = false,
		opts = { delay = 100 },
	},
	{ "nvim-mini/mini.ai", event = "VeryLazy", version = false },
	{
		"Wansmer/treesj",
		keys = {
			{ "<leader>m", "<cmd>TSJToggle<cr>", desc = "toggle blocks of code splitting/joining" },
		},
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			use_default_keymaps = false,
			check_syntax_error = true,
			max_join_length = 120,
			cursor_behavior = "hold",
			notify = true,
			dot_repeat = true,
			on_error = nil,
		},
	},
	{
		"dhananjaylatkar/cscope_maps.nvim",
		cmd = { "Cscope", "Cs" },
		opts = {
			skip_input_prompt = true,
			cscope = {
				db_file = "GTAGS",
				exec = "gtags-cscope",
				picker = "telescope",
			},
		},
	},
	{ "nvim-autopairs", event = "InsertEnter", config = true },
	{ import = "nvchad.blink.lazyspec" },
	{
		"saghen/blink.cmp",
		opts = function()
			local opts = require("nvchad.blink.config")
			opts.keymap = {
				preset = "super-tab",
				["<C-n>"] = { "select_next", "show", "fallback" },
			}
			opts.keymap["<CR>"] = { "hide", "fallback" }
			opts.completion.menu.draw.components.label = {
				text = function(ctx)
					if ctx.item.client_name == "clangd" and ctx.item.kind == 3 then
						local detail = ctx.item.detail or ""
						return ctx.label .. " -> " .. detail
					end
					return ctx.label
				end,
			}
			opts.completion.menu.draw.columns = {
				{ "kind_icon", gap = 1 },
				{ "label", "label_description" },
			}
			opts.completion.menu.scrollbar = true
			return opts
		end,
	},
	{
		"kevinhwang91/nvim-bqf",
		dependencies = {
			"junegunn/fzf",
		},
		ft = "qf",
	},
	{
		"echasnovski/mini.align",
		version = false,
		event = "VeryLazy",
		config = function(opt)
			require("mini.align").setup(opt)
		end,
	},
	{
		"monkoose/matchparen.nvim",
		event = "VeryLazy",
		opts = {
			enabled = true,
			hl_group = "MatchParen",
		},
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" }, -- if you use the mini.nvim suite
		opts = {},
	},
	{
		"lewis6991/gitsigns.nvim",
		event = "User FilePost",
		opts = function()
			return require("configs.gitsigns")
		end,
	},
	{
		"b0o/incline.nvim",
		event = "LspAttach",
		dependencies = { "nvim-navic", "nvim-web-devicons" },
		config = function()
			require("configs.incline")
		end,
	},
	{
		"hat0uma/csvview.nvim",
		cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
		opts = {
			view = {
				display_mode = "border",
			},
		},
	},
	{
		"NeogitOrg/neogit",
		lazy = true,
		cmd = "Neogit",
		keys = {
			{ "<leader>gg", "<cmd>Neogit<cr>", desc = "Show Neogit UI" },
		},
	},
	{ "sindrets/diffview.nvim", lazy = false },
	{
		"folke/lazydev.nvim",
		ft = { "lua" },
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},
	{
		"j-hui/fidget.nvim",
		event = "LspAttach",
		opts = {},
	},
	{
		"hedyhli/outline.nvim",
		lazy = true,
		cmd = { "Outline", "OutlineOpen" },
		keys = { -- Example mapping to toggle outline
			{ "<leader>s", "<cmd>Outline<CR>", desc = "Toggle outline" },
		},
		opts = {
			outline_window = {
				auto_close = true,
			},
		},
	},
}

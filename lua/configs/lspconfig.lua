local version = vim.version()
if version.minor < 11 or (version.minor == 11 and version.patch < 6) then
	error("nvim-lspconfig may not support current version")
end

require("lspconfig")

local M = {}
local map = vim.keymap.set
local lspGroup = vim.api.nvim_create_augroup("LspDocHighlight", {})
local navic = require("nvim-navic")

local settings = {
	"html",
	"cssls",
	"cmake",
	"gopls",
	"jdtls",
	"rust_analyzer",
	"emmet_ls",
	"tailwindcss",
	"csharp_ls",
	"bashls",
	"systemd_lsp",
	gradle_ls = {
		filetypes = { "gradle", "groovy", "kotlin" },
		allowParallelRun = true,
	},
	-- old config for new tsc
	tsgo = {
		cmd = { vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "tsc"), "--lsp", "--stdio" },
	},
	pylsp = {
		settings = {
			pylsp = {
				plugins = {
					pycodestyle = {
						enable = true,
						maxLineLength = 120,
					},
				},
			},
		},
	},
	jsonls = {
		settings = {
			json = {
				schemas = require("schemastore").json.schemas(),
				validate = { enable = true },
			},
		},
	},
	clice = {
		cmd = { "clice", "serve" },
		filetypes = { "c", "cpp" },
		settings = {
			inlayHints = { enable = true },
		},
	},
	lua_ls = {
		settings = {
			-- diagnostics = {
				-- 	globals = { "vim" },
				-- },
				workspace = {
					library = {
						vim.fn.expand("$VIMRUNTIME/lua"),
						vim.fn.stdpath("data") .. "/lazy/ui/nvchad_types",
						vim.fn.stdpath("data") .. "/lazy/lazy.nvim/lua/lazy",
						"${3rd}/luv/library",
					},
				},
			},
		},
	}

	local function check_triggeredChars(triggerChars)
		local cur_line = vim.api.nvim_get_current_line()
		local pos = vim.api.nvim_win_get_cursor(0)[2]
		local prev_char = cur_line:sub(pos - 1, pos - 1)
		local cur_char = cur_line:sub(pos, pos)

		for _, char in ipairs(triggerChars) do
			if cur_char == char or prev_char == char then
				return true
			end
		end
	end


	---@param client vim.lsp.Client
	---@param bufnr integer
	---@param lsp_name string
	M.on_attach = function(client, bufnr)
		local function opts(desc)
			return { buffer = bufnr, desc = "LSP " .. desc }
		end

		if client:supports_method("textDocument/documentSymbol") then
			navic.attach(client, bufnr)
		end

		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end

		if client:supports_method("textDocument/documentHighlight") then
			vim.api.nvim_create_autocmd("CursorMoved", {
				group = lspGroup,
				callback = function()
					vim.lsp.buf.clear_references()
				end,
				buffer = bufnr,
			})
		end

		map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts("Add workspace folder"))
		map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts("Remove workspace folder"))

		map("n", "<leader>wl", function()
			print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
		end, opts("List workspace folders"))

		map("n", "<F1>", ":Telescope lsp_document_symbols<CR>", opts("show current symbols"))
		map("n", "<leader>ds", function()
			require("telescope.builtin").lsp_document_symbols({
				symbol_width = 0.6,
				symbol_type_width = 0.1,
				fname_width = 0.3,
			})
		end, opts("show current symbols"))
		map("n", "<leader>q", ":Telescope diagnostics<CR>", opts("show diagnostics window"))
		map("n", "]d", function()
			vim.diagnostic.jump({ count = 1 })
		end, opts("goto prev dignositc"))
		map("n", "[d", function()
			vim.diagnostic.jump({ count = -1 })
		end, opts("goto prev dignositc"))
		map("n", "<leader>lf", vim.diagnostic.open_float, opts("show float diagnostic"))
		map("n", "gr", ":Telescope lsp_references<CR>", opts("show reference"))

		map("n", "gd", ":Telescope lsp_definitions<CR>", opts("Go to declaration"))
		map("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
		map("n", "<leader>D", vim.lsp.buf.type_definition, opts("Go to type definition"))

		map("n", "<leader>ra", require("nvchad.lsp.renamer"), opts("NvRenamer"))

		map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts("Add workspace folder"))
		map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts("Remove workspace folder"))
		map("n", "<leader>wl", function()
			print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
		end, opts("List workspace folders"))
	end

	M.capabilities = (function()
		local cap = vim.lsp.protocol.make_client_capabilities()
		cap.textDocument.completion.completionItem = {
			documentationFormat = { "markdown", "plaintext" },
			snippetSupport = true,
			preselectSupport = true,
			insertReplaceSupport = true,
			labelDetailsSupport = true,
			deprecatedSupport = true,
			commitCharactersSupport = true,
			tagSupport = { valueSet = { 1 } },
			resolveSupport = {
				properties = {
					"documentation",
					"detail",
					"additionalTextEdits",
				},
			},
		}
		return cap
	end)()

	M.setup = function()
		dofile(vim.g.base46_cache .. "lsp")
		require("nvchad.lsp").diagnostic_config()

		vim.api.nvim_create_autocmd("LspAttach", {
			group = lspGroup,
			callback = function(args)
				local client = vim.lsp.get_client_by_id(args.data.client_id)

				if client ~= nil then
					M.on_attach(client, args.buf)
				end
			end,
		})

		for k, v in pairs(settings) do
			local name = type(k) == "string" and k or v

			if type(v) ~= "table" then
				v = {}
			end

			vim.lsp.config(name, v)
			vim.lsp.enable(name)
		end
	end
return M

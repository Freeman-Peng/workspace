local M = {

	ui ={
    telescope = { style = "bordered" },

		lsp_semantic_tokens = true,

		hl_override = {
			Comment = { italic = true },
			["@comment"] = { italic = true },
		},
		tabufline = {
			order = { "treeOffset", "buffers", "tabs" },
		},
		cmp = {
      icons_left = true, -- only for non-atom styles
			format_colors = {
				tailwind = true,
			},
		},

		statusline = {
			theme = "default",
			separator_style = "default",
			order = { "mode", "f", "git", "%=", "lsp_msg", "%=", "lsp", "cwd", "xyz", "abc" },
			modules = {
				abc = function()
					return "hi"
				end,

				xyz = "hi",
				f = "%F",
			},
		},
	},

  -- lsp = { signature = false },

	base46 = {
		theme = "kanagawa",
	}
}

return M

-- lua/plugins/smart-splits.lua
return {
	"mrjones2014/smart-splits.nvim",
	event = "VeryLazy",
	opts = { multiplexer_integration = true, at_edge = "wrap" },
	keys = {
		{
			"<C-h>",
			function()
				require("smart-splits").move_cursor_left()
			end,
			desc = "Move left",
		},
		{
			"<C-j>",
			function()
				require("smart-splits").move_cursor_down()
			end,
			desc = "Move down",
		},
		{
			"<C-k>",
			function()
				require("smart-splits").move_cursor_up()
			end,
			desc = "Move up",
		},
		{
			"<C-l>",
			function()
				require("smart-splits").move_cursor_right()
			end,
			desc = "Move right",
		},
		{
			"<A-h>",
			function()
				require("smart-splits").resize_left(3)
			end,
			desc = "Resize ←",
		},
		{
			"<A-j>",
			function()
				require("smart-splits").resize_down(3)
			end,
			desc = "Resize ↓",
		},
		{
			"<A-k>",
			function()
				require("smart-splits").resize_up(3)
			end,
			desc = "Resize ↑",
		},
		{
			"<A-l>",
			function()
				require("smart-splits").resize_right(3)
			end,
			desc = "Resize →",
		},
	},
}

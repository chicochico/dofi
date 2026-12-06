-- tmux prefix and pane navigation
rex.bind("ctrl+s>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+s>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+s>z", "pane.zoom")
rex.bind("ctrl+s>shift+4", "session.rename")
rex.bind("ctrl+s>,", "client.tab.rename")
rex.bind("ctrl+s>[", "pane.copy_mode.enter")

-- tmux repeatable resizing
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+s>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("ctrl+s>shift+h", "pane.resize", { direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+s>shift+j", "pane.resize", { direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+s>shift+k", "pane.resize", { direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+s>shift+l", "pane.resize", { direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { direction = "right" })

-- tmux splits and tabs
rex.action{
  name = "split_across_tab",
  title = "Split Across Tab",
  args = { direction = "string" },
  run = function(_, args)
    local view, view_err = rex.session.view{}
    if view_err then error(view_err, 0) end

    -- Anchor to the tiled layout's root so the new pane spans the whole tab.
    for _, window in ipairs(view.windows) do
      if window.window_id == view.active_window_id then
        for _, layer in ipairs(window.layers) do
          if layer.kind == "tiled" then
            local root = layer.layout
            local result, split_err = rex.session.new_split{
              anchor_id = root.split and root.split.split_id or root.block_id,
              direction = args.direction,
              side = "after",
              ratio = 0.7,
              layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell" },
              focus = true,
            }
            if split_err then error(split_err, 0) end
            return result
          end
        end
      end
    end
    error("No tiled layout in the active tab", 0)
  end,
}

rex.bind("ctrl+s>shift+\\", "split_across_tab", { direction = "horizontal" })
rex.bind("ctrl+s>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+s>-", "pane.split", { direction = "down" })
rex.bind("ctrl+s>shift+-", "split_across_tab", { direction = "vertical" })

local awful = require "awful"
local wibox = require "wibox"
-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
  -- buttons for the titlebar
  local buttons = {
    awful.button({}, 1, function()
      c:activate { context = "titlebar", action = "mouse_move" }
    end),
    awful.button({ "Shift" }, 1, function()
      c:activate { context = "titlebar", action = "mouse_resize" }
    end),
    awful.button({}, 3, function()
      c:activate { context = "titlebar", action = "mouse_resize" }
    end),
  }

  awful
    .titlebar(c, {
      size = 37.5,
    })
    :setup {
      { -- Middle
        { -- Title
          align = "center",
          widget = awful.titlebar.widget.titlewidget(c),
        },
        buttons = buttons,
        layout = wibox.layout.flex.horizontal,
      },

      {
        { -- Right
          awful.titlebar.widget.closebutton(c),
          layout = wibox.layout.fixed.horizontal,
        },
        widget = wibox.container.margin,
        margins = 14,
      },
      layout = wibox.layout.stack,
    }
end)

-- imagine using titlebars for tiled windows
screen.connect_signal("arrange", function(s)
  -- don't do anything if there's no selected tag
  if not s.selected_tag then
    return
  end

  local layout = s.selected_tag.layout.name
  for _, c in pairs(s.clients) do
    if not c.titlebar_disabled and (layout == "floating" or c.floating or c.maximized) then
      if c.class ~= "quake" and c.class ~= "Vncviewer" then
        awful.titlebar.show(c)
      end
    else
      awful.titlebar.hide(c)
    end
  end
end)

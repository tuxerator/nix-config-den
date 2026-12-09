local vars = require("core.variables")
local mainMod = vars.mainMod

-- Fire only the dispatcher for the active workspace's layout.
---@param bind_table table<string, HL.Dispatcher>
---@return fun()
local function layout_bind(bind_table)
	return function()
		local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
		if not workspace then
			return
		end
		local dispatcher = bind_table[workspace.tiled_layout] or bind_table.default
		if dispatcher then
			hl.dispatch(dispatcher)
		end
	end
end

hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("uwsm app -- " .. vars.terminal))
hl.bind(mainMod .. " + SHIFT + delete", hl.dsp.exec_cmd("hyprctl dispatch exit"))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(
	mainMod .. " + T",
	layout_bind({
		scrolling = hl.dsp.layout("fit active"),
		dwindle = hl.dsp.layout("togglesplit"),
		master = hl.dsp.layout("mfact +0.1"),
		monocle = hl.dsp.layout("cyclenext"),
	})
)

local focus_dirs = {
	left = { msg = "l", dir = "left", arrow = "left", vim = "H" },
	right = { msg = "r", dir = "right", arrow = "right", vim = "L" },
	up = { msg = "u", dir = "up", arrow = "up", vim = "K" },
	down = { msg = "d", dir = "down", arrow = "down", vim = "J" },
}

local function focus_action(msg, dir)
	return layout_bind({
		scrolling = hl.dsp.focus({ direction = dir }),
		dwindle = hl.dsp.focus({ direction = dir }),
		master = hl.dsp.focus({ direction = dir }),
		monocle = hl.dsp.focus({ direction = dir }),
	})
end

for _, d in pairs(focus_dirs) do
	hl.bind(mainMod .. " + " .. d.arrow, focus_action(d.msg, d.dir))
	hl.bind(mainMod .. " + " .. d.vim, focus_action(d.msg, d.dir))
end

local function move_action(dir, scrolling_msg)
	local normal = hl.dsp.window.move({ direction = dir })
	return layout_bind({
		scrolling = scrolling_msg and hl.dsp.layout(scrolling_msg) or normal,
		dwindle = normal,
		master = normal,
		monocle = normal,
	})
end

hl.bind(mainMod .. " + SHIFT + H", move_action("left", "consume_or_expel prev"))
hl.bind(mainMod .. " + SHIFT + L", move_action("right", "consume_or_expel next"))
hl.bind(mainMod .. " + SHIFT + J", move_action("down"))
hl.bind(mainMod .. " + SHIFT + K", move_action("up"))

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scrolling-only: these no-op on other layouts.
hl.bind(mainMod .. " + period", layout_bind({ scrolling = hl.dsp.layout("move +col") }))
hl.bind(mainMod .. " + comma", layout_bind({ scrolling = hl.dsp.layout("move -col") }))
hl.bind(mainMod .. " + SHIFT + period", layout_bind({ scrolling = hl.dsp.layout("swapcol r") }))
hl.bind(mainMod .. " + SHIFT + comma", layout_bind({ scrolling = hl.dsp.layout("swapcol l") }))
hl.bind(mainMod .. " + bracketright", layout_bind({ scrolling = hl.dsp.layout("colresize +conf") }))
hl.bind(mainMod .. " + bracketleft", layout_bind({ scrolling = hl.dsp.layout("colresize -conf") }))
hl.bind(mainMod .. " + F", layout_bind({ scrolling = hl.dsp.layout("fit_into_view") }))

local function wheel_action(delta, workspace)
	return layout_bind({
		scrolling = hl.dsp.layout("move " .. delta),
		dwindle = hl.dsp.focus({ workspace = workspace }),
		master = hl.dsp.focus({ workspace = workspace }),
		monocle = hl.dsp.focus({ workspace = workspace }),
	})
end

hl.bind(mainMod .. " + mouse_down", wheel_action("+col", "e+1"))
hl.bind(mainMod .. " + mouse_up", wheel_action("-col", "e-1"))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

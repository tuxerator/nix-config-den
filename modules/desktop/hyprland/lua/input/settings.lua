hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "altgr-intl",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = true,
		},
	},
})

-- 3-finger horizontal swipe: scroll the tape on scrolling workspaces,
-- and cross to the neighbouring workspace past either end of the tape.
local swipe = {
	layout = nil,
	first = nil,
	last = nil,
	total = 0,
}

local function column_index(window)
	if not window or window.floating or not window.layout then
		return nil
	end
	local column = window.layout.column
	return column and column.index or nil
end

local function column_bounds(workspace)
	local first, last
	for _, w in ipairs(hl.get_windows({ workspace = workspace })) do
		local i = column_index(w)
		if i then
			first = first and math.min(first, i) or i
			last = last and math.max(last, i) or i
		end
	end
	return first, last
end

local function switch_workspace(total)
	hl.dispatch(hl.dsp.focus({ workspace = total < 0 and "e+1" or "e-1" }))
end

local SWIPE_THRESHOLD = 60

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- hl.gesture({
-- 	fingers = 3,
-- 	direction = "horizontal",
-- 	action = {
-- 		start = function()
-- 			local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
-- 			swipe.layout = workspace and workspace.tiled_layout or nil
-- 			swipe.total = 0
-- 			if swipe.layout == "scrolling" and workspace then
-- 				swipe.first, swipe.last = column_bounds(workspace)
-- 			end
-- 		end,
--
-- 		update = function(e)
-- 			local dx = e.delta and e.delta.x or 0
-- 			swipe.total = swipe.total + dx
-- 			if swipe.layout ~= "scrolling" then
-- 				return
-- 			end
--
-- 			local step = math.floor(math.abs(dx))
-- 			if step == 0 then
-- 				return
-- 			end
-- 			-- "move +N" scrolls toward earlier columns, matching a rightward swipe.
-- 			local offset = hl.get_scrolling_offset()
-- 			hl.set_scrolling_offset(math.max(0, offset - dx))
--
-- 		end,
--
-- 		finish = function(e)
-- 			local total = swipe.total
-- 			if swipe.layout == "scrolling" and (e.cancelled or math.abs(total) < SWIPE_THRESHOLD) then
-- 			    hl.dispatch(hl.dsp.layout("fit_into_view"))
-- 			    return
-- 			end
--
-- 			if math.abs(total) < SWIPE_THRESHOLD then return end
--
-- 			if swipe.layout == "scrolling" then
-- 			    local idx = column_index(hl.get_active_window())
-- 			    local forward = total < 0
-- 			    local at_end = idx and swipe.first and swipe.last and
-- 			        (forward and idx == swipe.last or not forward and idx == swipe.first)
-- 			    if at_end then
-- 			        switch_workspace(total)
-- 			        return
-- 			    end
-- 			    hl.dispatch(hl.dsp.layout("fit_into_view"))
-- 			else
-- 			    switch_workspace(total)
-- 			end
-- 		end,
-- 	},
-- })

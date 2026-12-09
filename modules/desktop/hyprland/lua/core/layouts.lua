hl.config({
	general = {
		layout = "scrolling",
	},
	scrolling = {
		fullscreen_on_one_column = true, -- single column fills the screen
		column_width = 0.5, -- 0.1–1.0
		focus_fit_method = 1, -- 0=center, 1=fit (2=clamped_center on newer builds)
		follow_focus = 2, -- 0=off, 1=on click/“soft”, 2=follow any focus
		follow_min_visible = 0.1, -- fraction of window that must be visible
		explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
		wrap_focus = true, -- `focus l/r` wraps instead of jumping monitors
		wrap_swapcol = true,
		direction = "right", -- "left"/"right"/"down"/"up"
	},
	binds = {
		scroll_event_delay = 50, -- ms between accepted scroll events; default 300 feels sluggish on a tape
		movefocus_cycles_fullscreen = true, -- needed to scroll away from layout-handled fullscreen windows
	},
	input = {
		follow_mouse_shrink = 3,
	},
})

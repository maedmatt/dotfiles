-- SPDX-License-Identifier: GPL-2.0-only
-- Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM
-- Local copy of OmniWM's default clock widget (default/widgets/clock) with two changes:
-- 1. The time keeps room for "00:00" instead of "00:00 PM", because this Mac uses a
--    24-hour clock and the unused " PM" room left a gap at the bar's right edge.
-- 2. 4 points of blank space after the time, so the last item on the bar sits about
--    1 mm further from the right screen edge. widgets/apple-menu does the same on the left.
-- Delete this folder to go back to OmniWM's built-in clock.

local look = require("../lib/look")
local calendar = require("../lib/calendar")

local EDGE_GAP = 4 -- points between the time and the bar's right end, on top of OmniWM's own margin

local function parts(ctx)
    local data = ctx.data
    local hour, minute, meridiem = string.match(string.gsub(data.clock, "\u{202F}", " "), "^(%d+)[:.](%d%d)%s*(%a*)$")
    if not hour then
        hour, minute, meridiem = os.date("%H"), os.date("%M"), ""
    end
    return { time = data.clock, date = data.date, hour = string.format("%02d", tonumber(hour)), minute = minute,
        meridiem = if meridiem ~= "" then string.lower(meridiem) else nil,
        showDate = ctx.select("settings", "date") ~= false, showIcon = ctx.select("settings", "icon") == true }
end

function render(ctx)
    local m = parts(ctx)
    local click = look.clockClick
    local behaviour = { onClick = click or ui.popout, onRightClick = if click then ui.popout else nil }
    local button = look.clockBar and look.clockBar(ctx, m)
    if not button then
        local scale = look.scale(ctx)
        local props = table.clone(behaviour)
        if ctx.data.bar.style.vertical then
            props.gap = 0
            props.pad = 2 * scale
            if m.showIcon then
                props[#props + 1] = look.glyph{ name = "calendar", size = 12 * scale }
            end
            props[#props + 1] = look.text{ text = m.hour, size = 11 * scale, weight = "medium" }
            props[#props + 1] = look.text{ text = m.minute, size = 11 * scale }
            if m.meridiem then
                props[#props + 1] = look.text{ text = m.meridiem, size = 9 * scale, color = "secondaryForeground" }
            end
        else
            props.gap = 8 * scale
            if m.showIcon then
                props[#props + 1] = look.glyph{ name = "calendar", size = look.px(ctx, "symbol") }
            end
            if m.showDate then
                props[#props + 1] = look.text{ text = m.date, size = 13 * scale, color = "secondaryForeground" }
            end
            props[#props + 1] = look.text{ text = m.time, size = 13 * scale, weight = "medium", reserve = "00:00" }
        end
        button = look.bar(ctx, props)
    end
    for key, value in behaviour do
        button[key] = value
    end
    if ctx.data.bar.style.vertical then
        return button
    end
    return ui.row{ gap = 0, button, ui.box{ w = EDGE_GAP, h = 1 } }
end

function popout(ctx)
    return calendar.popout(ctx)
end

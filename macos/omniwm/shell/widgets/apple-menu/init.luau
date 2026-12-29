-- SPDX-License-Identifier: GPL-2.0-only
-- Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM
-- Local copy of OmniWM's Apple menu widget (default/widgets/apple-menu) with one change:
-- 4 points of blank space before the Apple logo, so the first item on the bar sits
-- about 1 mm further from the left screen edge. widgets/clock does the same on the right.
-- Delete this folder to go back to OmniWM's built-in Apple menu.

local button = require("../lib/menu-button")

local EDGE_GAP = 4 -- points between the bar's left end and the Apple logo, on top of OmniWM's own margin

function render(ctx: Context)
    if not ctx.data.bar.style.hidesMenuBar then
        return ui.box{ w = 0, h = 0 }
    end
    local item = button.render(ctx, { symbol = "applelogo", action = "menu apple", help = omniwm.l10n("Apple Menu") })
    if ctx.data.bar.style.vertical then
        return item
    end
    return ui.row{ gap = 0, ui.box{ w = EDGE_GAP, h = 1 }, item }
end

return {
    profiles = {
        default = {
            center = {
                "clock-center",
            },
            leading = {
                "apple-menu",
                "omniwm",
                "workspaces",
                "scratchpads",
            },
            trailing = {
                "wifi",
                "battery-details",
                "control-center",
                "system-stats",
                "clock",
            },
            widgets = {
                ["active-window"] = {
                    display = "text_only",
                    maxWidth = 200,
                },
                workspaces = {
                    compact = true,
                    indicator = "numbers",
                },
            },
        },
    },
}

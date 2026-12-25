-- Look and feel configuration

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 1,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = "rgba(ffffff40)",
            inactive_border = "rgba(ffffff14)",
        },
    },
    group = {
        col = {
            border_active = "rgba(ffffff40)",
            border_inactive = "rgba(ffffff14)",
            border_locked_active = "rgba(ffffff80)",
            border_locked_inactive = "rgba(ffffff14)",
        },
        groupbar = {
            col = {
                active = "rgba(ffffff40)",
                inactive = "rgba(ffffff14)",
                locked_active = "rgba(ffffff80)",
                locked_inactive = "rgba(ffffff14)",
            },
        },
    },
    decoration = {
        dim_special = 0.3,
        rounding = 5,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1,
        blur = {
            size = 5,
            passes = 4,
            special = true,
        },
    },
})

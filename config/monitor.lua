hl.monitor({
    output = "DP-1",
    mode = "2560x1440@180",
    position = "1920x209",
    cm = "hdr",
    bitdepth = 10,
    vrr = 1,
    sdrbrightness = 2.2,
    sdrsaturation = 1.1,
})

hl.monitor({
    output = "DP-2",
    mode = "1920x1080@60",
    position = "840x0",
    transform = 1,
})

hl.monitor({
    output = "DP-3",
    mode = "1920x1080@60",
    position = "4480x0",
    transform = 3,
})

hl.workspace_rule({ workspace = "1", monitor = "DP-1", default=true})
hl.workspace_rule({ workspace = "2", monitor = "DP-2", default=true})
hl.workspace_rule({ workspace = "3", monitor = "DP-3", default=true})

hl.config({
    input =  {
        kb_layout = "se",
        kb_variant = "qwerty",
        scroll_factor = 0.5,
        follow_mouse = 1,
        float_switch_override_focus = 2,
        numlock_by_default = true,
        kb_variant = "",
        kb_options = "",
        kb_model = "",
        kb_rules = "",
    },
})
hl.config({
    general = {
        gaps_out = 10,
        gaps_workspaces = 10,
        layout = "dwindle"
    },

    decoration = {rounding = 8,},

    -- cursor = {no_hardware_cursors = 1,}
})
hl.config({animations = {enabled = true}})
hl.curve("overshot", {type = "bezier",points = { {0.13, 0.99}, {0.29, 1.1} }})
hl.animation({leaf = "windowsIn",enabled = true,speed = 4,bezier = "overshot",style = "slide"})
hl.animation({leaf = "windowsOut",enabled = true,speed = 5,bezier = "default",style = "popin 80%"})
hl.animation({leaf = "border",enabled = true,speed = 5,bezier = "default"})
hl.animation({leaf = "workspacesIn",enabled = true,speed = 6,bezier = "overshot",style = "slide"})
hl.animation({leaf = "workspacesOut",enabled = true,speed = 6,bezier = "overshot",style = "slidefade 80%"})

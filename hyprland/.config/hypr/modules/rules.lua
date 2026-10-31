local overlayLayerRule = hl.layer_rule({
    name      = 'wallpaper-overlay-swaybg',
    match     = { namespace = 'wallpaper' },
    animation = 'popin 80%'
})
overlayLayerRule:set_enabled(true)

hl.workspace_rule({
    workspace = 'special:special',
    layout = 'scrolling',
})

hl.on("workspace.created", function(ws)
    if ws.name == "special:special" and ws.is_empty then
        local rules = {
            float = true,
            center = true,
            size = { '(monitor_w*0.75)', '(monitor_h*0.75)' }
        }
        hl.exec_cmd(terminal, rules)
    end
end)

hl.window_rule({
    -- Ignore maximize requests from all apps.
    name           = 'suppress-maximize-events',
    match          = { class = '.*' },
    suppress_event = 'maximize',
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name     = 'fix-xwayland-dragging',
    match    = {
        class      = '^$',
        title      = '^$',
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({ match = { float = false, workspace = 'w[tv1]s[false]' }, border_size = 0 })
hl.window_rule({ match = { pin = true }, border_color = 'rgba(005A9CEE)' })
hl.window_rule({ match = { workspace = 's[true]' }, border_color = 'rgba(5D9FBDEE)', border_size = 1 })

hl.window_rule({
    match = {
        title = '^(' ..
            'DevTools' ..
            '|All Files' ..
            '|Save As.*' ..
            '|Save File' ..
            '|Enter name of file to save to.*' ..
            '|.*wants to save' ..
            '|Open File.*' ..
            '|.*wants to open' ..
            '|Save screenshot' ..
            ')$'
    },
    float = true,
    center = true,
    size = { '(monitor_w*0.75)', '(monitor_h*0.75)' }
})

hl.window_rule({
    match = { initial_title = '^$', initial_class = 'firefox' },
    float = true,
    center = true,
    size = { '(monitor_w*0.75)', '(monitor_h*0.75)' }
})

hl.window_rule({
    match = {
        initial_class = '^(' ..
            'nm-.*' ..
            '|blueman-manager' ..
            '|hyprland-share-picker' ..
            ')$'
    },
    float = true,
    center = true,
    size = { '(monitor_w*0.5)', '(monitor_h*0.5)' }
})

hl.window_rule({
    match = { class = 'flameshot', title = '^(Configuration|Capture Launcher)$' }, -- flameshot launcher
    float = true,
    center = true,
})

hl.window_rule({
    match = { title = '(test-.*|quickshell)' },
    no_anim = true,
    float = true,
})

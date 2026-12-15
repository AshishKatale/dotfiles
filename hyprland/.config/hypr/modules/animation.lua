hl.config({
  animations = {
    enabled = true
  },
})

hl.animation({ leaf = 'windows', enabled = true, speed = 2.5, bezier = 'default' })
hl.animation({ leaf = 'windowsOut', enabled = true, speed = 2.5, bezier = 'default', style = 'popin 80%' })
hl.animation({ leaf = 'fade', enabled = true, speed = 2, bezier = 'default' })
hl.animation({ leaf = 'workspaces', enabled = true, speed = 2.5, bezier = 'default' })
hl.animation({ leaf = 'layers', enabled = true, speed = 2.5, bezier = 'default', style = 'slide top' })
hl.animation({ leaf = 'specialWorkspace', enabled = true, speed = 2.5, bezier = 'default', style = 'slide' })
hl.animation({ leaf = 'zoomFactor', enabled = true, speed = 3, bezier = 'default' })
hl.animation({ leaf = 'border', enabled = false })
hl.animation({ leaf = 'borderangle', enabled = false })

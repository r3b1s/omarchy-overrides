-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Quattro owns bootstrap path setup and all stock desktop defaults.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Personal application bindings replace Omarchy's preinstalled-app shortcuts,
-- while core window-manager, shell, media, and utility bindings stay loaded.
omarchy_preinstalled_bindings = false
require("default.hypr.omarchy")

-- Personal overrides load after packaged defaults so updates remain additive.
require("hypr.monitors")
require("hypr.input")
require("hypr.looknfeel")
require("hypr.windows")
require("hypr.actions")
require("hypr.bindings")
require("hypr.layouts")
require("hypr.autostart")

-- Keep Quattro's dynamic config toggles available.
require("default.hypr.toggles")

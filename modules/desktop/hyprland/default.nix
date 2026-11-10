{ den, ... }:
{
  den.aspects.desktop.hyprland = {
    nixos = {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
        xwayland.enable = true;
      };
    };

    homeManager = {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        package = null;
        portalPackage = null;
        systemd.enable = false;

        extraLuaFiles = {
          "core.variables" = ./lua/core/variables.lua;
          "core.environment" = ./lua/core/environment.lua;
          "core.monitors" = ./lua/core/monitors.lua;

          "ui.appearance" = ./lua/ui/appearance.lua;

          "input.settings" = ./lua/input/settings.lua;
          "input.keybinds" = ./lua/input/keybinds.lua;

          "rules.windows" = ./lua/rules/windows.lua;
        };
      };
    };
  };
}

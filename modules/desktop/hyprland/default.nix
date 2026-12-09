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

    homeManager =
      {
        monitors,
        noctalia-compositor,
        lib,
        ...
      }:
      {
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
            "core.layouts" = ./lua/core/layouts.lua;
            "core.00-monitors".content = lib.concatMapStrings (m: ''
                hl.monitor({
                    output = "${m.monitor}",
                    mode = "${m.mode}",
                    position = "${m.position}",
                    scale = "${lib.toString m.scale}",
              })'') (lib.flatten monitors);

            "ui.appearance" = ./lua/ui/appearance.lua;

            "input.settings" = ./lua/input/settings.lua;
            "input.keybinds" = ./lua/input/keybinds.lua;

            "rules.windows" = ./lua/rules/windows.lua;
          }
          // (import ./_noctalia.nix {
            inherit lib;
            noctalia = noctalia-compositor;
          });
        };
      };
  };
}

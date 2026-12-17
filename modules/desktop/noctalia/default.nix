{ den, ... }: {
  den = {
    quirks.noctalia-compositor = {
      description = ''
        Noctalia compositor integration: keybinds, window rules and layer rules.

        Binds use { mods, key, command } where command is a Noctalia IPC
        subcommand run as `noctalia msg <command>`. Windows use a generic
        { match, float, size } shape and layers use { match, animations, blur,
        blurPopups, ignoreAlpha }. Each compositor applies the fields it
        supports.
      '';
    };

    aspects.desktop.noctalia = {
      nixos = {
        programs.noctalia = {
          enable = true;
          recommendedServices.enable = true;
        };
      };

      homeManager =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          programs.noctalia = {
            enable = true;
            systemd.enable = true;
            settings = {
              shell = {
                launch_apps_as_systemd_services = true;
                polkit_agent = true;
              };

              desktop_widgets = {
                enabled = true;
                schema_version = 2;
                widget_order = [ "clock_main" ];

                widgets = {
                  clock_main = {
                    type = "clock";
                    settings = {
                      format = "{:%H:%M";
                      center_text = true;
                    };
                  };
                };
              };

              idle = {
                behavior = {
                  lock = {
                    timeout = 600;
                    action = "lock";
                    enabled = true;
                  };
                  screen-off = {
                    enabled = false;
                  };
                };
              };

              lockscreen = {
                blurred_desktop = true;
              };

              plugins = {
                enabled = [
                  "noctalia/wallpaper_depth"
                ];
                auto_update = "official";
              };
            };
          };

          home.packages = with pkgs; [
            (python3.withPackages (
              python-pkgs: with python-pkgs; [
                numpy
                pillow
                onnxruntime
              ]
            ))
          ];

          systemd.user.services.noctalia.Service.ExecStart = lib.mkForce (
            toString (
              pkgs.writeShellScript "noctalia-start" ''
                # A systemd --user service is in the "manager" session, not the
                # compositor session. Noctalia resolves logind via XDG_SESSION_ID,
                # so point it at the user's display session.
                for _ in {1..50}; do
                  XDG_SESSION_ID="$(loginctl show-user "$(id -un)" --property=Display --value 2>/dev/null)"
                  [ -n "$XDG_SESSION_ID" ] && break
                  sleep 0.1
                done
                export XDG_SESSION_ID
                exec ${lib.getExe config.programs.noctalia.package}
              ''
            )
          );
        };

      noctalia-compositor = {
        binds = [
          {
            mods = [ "SUPER" ];
            key = "space";
            command = "panel-toggle launcher";
          }
          {
            mods = [ "SUPER" ];
            key = "S";
            command = "panel-toggle control-center";
          }
          {
            mods = [
              "SUPER"
              "N"
            ];
            key = "S";
            command = "settings-toggle";
          }
          {
            mods = [ "ALT" ];
            key = "Tab";
            command = "window-switcher hold";
          }
          {
            mods = [
              "ALT"
              "SHIFT"
            ];
            key = "Tab";
            command = "window-switcher hold reverse";
          }

          {
            key = "XF86AudioRaiseVolume";
            command = "volume-up";
            repeat = true;
            locked = true;
          }
          {
            key = "XF86AudioLowerVolume";
            command = "volume-down";
            repeat = true;
            locked = true;
          }
          {
            key = "XF86AudioMute";
            command = "volume-mute";
            repeat = true;
            locked = true;
          }
          {
            key = "XF86AudioMicMute";
            command = "mic-mute";
            repeat = true;
            locked = true;
          }
          {
            key = "XF86MonBrightnessUp";
            command = "brightness-up";
            repeat = true;
            locked = true;
          }
          {
            key = "XF86MonBrightnessDown";
            command = "brightness-down";
            repeat = true;
            locked = true;
          }
        ];

        windows = [
          {
            name = "noctalia-settings";
            match = {
              appId = "dev.noctalia.Noctalia";
            };
            float = true;
            size = {
              width = 1080;
              height = 920;
            };
          }
        ];

        layers = [
          {
            name = "noctalia-no-anim";
            match = {
              namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
            };
            animations = false;
          }
          {
            name = "noctalia-blur";
            match = {
              namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
            };
            blur = true;
            blurPopups = true;
            ignoreAlpha = 0.5;
          }
        ];
      };
    };
  };
}

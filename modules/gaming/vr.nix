{ den, ... }: {
  den.aspects.gaming.vr = {
    nixos = {
      programs.alvr = {
        enable = true;
        openFirewall = true;
      };

      services.monado = {
        enable = true;
        defaultRuntime = true; # Register as default OpenXR runtime
      };
      systemd.user.services.monado.environment = {
        STEAMVR_LH_ENABLE = "1";
        XRT_COMPOSITOR_COMPUTE = "1";
      };
    };

    homeManager = { config, ... }: {
      # xdg.configFile."openxr/1/active_runtime.json".text = ''
      #   {
      #      "file_format_version": "1.0.0",
      #       "runtime": {
      #       "VALVE_runtime_is_steamvr": true,
      #       "library_path": "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/SteamVR/bin/linux64/vrclient.so",
      #       "name": "SteamVR"
      #       }
      #   }
      # '';
    };
  };
}

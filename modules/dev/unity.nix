{ den, ... }: {
  den.aspects.dev.unity = {
    homeManager = { pkgs, lib, ... }: {
      nixpkgs.config.allowUnfreePackages = [
        "unityhub"
        "corefonts"
      ];

      home.packages = with pkgs; [
        ((unityhub.override { extraLibs = fhsPkgs: [ fhsPkgs.openxr-loader ]; }).overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            wrapProgram $out/opt/unityhub/unityhub \
              --prefix LD_LIBRARY_PATH : "${pkgs.ncurses}/lib"
          '';
        }))
        alacritty
        roslyn-ls
        dotnet-sdk_10
        mono
      ];
    };
  };
}

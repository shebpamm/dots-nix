{ ... }:
{
  flake.wrappers.keybard =
    args@{
      lib,
      pkgs,
      wlib,
      ...
    }:
    let
      appImage = rec {
        pname = "keybard-overlay";
        version = "x4.6.13";

        src = pkgs.fetchurl {
          url = "https://github.com/svalboard/keybard/releases/download/${version}/KeybardOverlay-x86_64.AppImage";
          hash = "sha256-7TkHDMznhVsRhdL60YiJS+YRCuQ4bw5qYHuMkjNtwgo=";
        };
      };

      contents = pkgs.appimageTools.extract appImage;
      package = pkgs.appimageTools.wrapType2 (
        appImage
        // {
          extraPkgs = pkgs: [ pkgs.zstd ];

          extraInstallCommands = ''
            install -Dm644 ${contents}/keybard-overlay.desktop $out/share/applications/keybard-overlay.desktop
            install -Dm644 ${contents}/keybard-overlay.png $out/share/pixmaps/keybard-overlay.png
          '';

          meta = {
            description = "Desktop overlay for the active Svalboard layout";
            homepage = "https://github.com/svalboard/keybard";
            mainProgram = "keybard-overlay";
            platforms = [ "x86_64-linux" ];
          };
        }
      );
    in
    {
      imports = [
        wlib.modules.default
        wlib.modules.systemd
      ];

      options.deviceUsers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "NixOS users to grant access to Svalboard devices.";
      };

      config = {
        inherit package;
        binName = "keybard-overlay";

        systemd.user.service.keybard = {
          Unit = {
            Description = "Keybard Overlay";
            PartOf = [ "graphical-session.target" ];
          };
          Install.WantedBy = [ "graphical-session.target" ];
          Service = {
            Type = "exec";
            ExecStart = "${placeholder args.config.outputName}/bin/${args.config.binName} --no-open";
            Restart = "on-failure";
            RestartSec = 5;
          };
        };

        install.modules.nixos =
          { config, lib, ... }:
          let
            cfg = args.config.install.getWrapperConfig config;
          in
          {
            config = lib.mkIf (cfg.enable || cfg.deviceUsers != [ ]) {
              users.extraGroups.plugdev.members = cfg.deviceUsers;
              users.extraGroups.dialout.members = cfg.deviceUsers;
              services.udev.extraRules = ''
                KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="404[4-9a-d]", MODE="0660", GROUP="plugdev", TAG+="uaccess"
              '';
            };
          };
      };
    };
}

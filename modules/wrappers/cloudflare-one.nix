{ ... }:
{
  flake.wrappers.cloudflare-one =
    args@{
      config,
      lib,
      wlib,
      pkgs,
      ...
    }:
    let
      package = pkgs.stdenv.mkDerivation rec {
        pname = "cloudflare-one";
        version = "2026.8.2115.0";

        src = pkgs.fetchurl {
          url = "https://downloads.cloudflareclient.com/v1/download/trixie-intel/version/${version}";
          hash = "sha256-mwyROn5ukKL6T4O/I876XkmWmTy9+F3CScwUwsrFyas=";
        };

        nativeBuildInputs = with pkgs; [
          dpkg
          autoPatchelfHook
        ];

        buildInputs = with pkgs; [
          stdenv.cc.cc.lib
          dbus
          nss
          tpm2-tss
          libpcap
          gtk3
          glib
          pango
          cairo
          harfbuzz
          atk
          gdk-pixbuf
          libayatana-appindicator
          libayatana-indicator
          libdbusmenu
          webkitgtk_4_1
          libsoup_3
          libepoxy
          fontconfig
          curl
          zlib
        ];

        # warp-dex wants an old libpcap ABI, and libdartjni's libjvm.so is an
        # optional JNI hook that neither binary needs to run.
        autoPatchelfIgnoreMissingDeps = [
          "libpcap.so.0.8"
          "libjvm.so"
        ];

        unpackPhase = ''
          runHook preUnpack
          dpkg -x $src .
          runHook postUnpack
        '';

        installPhase = ''
          runHook preInstall
          mkdir -p $out/lib $out/share
          cp -r bin $out/bin
          cp -r usr/lib/warp $out/lib/warp
          cp -r usr/share/applications $out/share/applications
          cp -r usr/share/icons $out/share/icons

          substituteInPlace $out/share/applications/com.cloudflare.warp.desktop \
            --replace-fail "/bin/warp-cli" "$out/bin/warp-cli"

          rm $out/bin/warp-taskbar
          ln -s $out/lib/warp/warp-taskbar $out/bin/warp-taskbar
          runHook postInstall
        '';
      };
    in
    {
      imports = [
        wlib.modules.default
        wlib.modules.systemd
      ];

      options.taskbar = lib.mkEnableOption "the Cloudflare One taskbar GUI";

      config = {
        inherit package;
        binName = "warp-svc";
        exePath = "bin/warp-svc";

        wrapperVariants.warp-taskbar = {
          package = package;
          exePath = "bin/warp-taskbar";
          binName = "warp-taskbar";
          env.LD_LIBRARY_PATH = "${package}/lib/warp/lib";
        };

        systemd.system.service.warp-svc = {
          Unit = {
            Description = "Cloudflare Zero Trust Client Daemon";
            After = [ "network-pre.target" ];
          };
          Install.WantedBy = [ "multi-user.target" ];
          Service = {
            Type = "simple";
            ExecStart = "${package}/bin/warp-svc";
            DynamicUser = true;
            Environment = [
              "PATH=${
                lib.makeBinPath [
                  pkgs.iproute2
                  pkgs.nftables
                  pkgs.iptables
                  pkgs.gnupg
                  pkgs.libcap
                ]
              }"
            ];
            # warp-svc execve()s /usr/sbin/nft; bind the NixOS binary at
            # that path only inside this unit's private mount namespace.
            BindReadOnlyPaths = [ "${pkgs.nftables}/bin/nft:/usr/sbin/nft" ];
            CapabilityBoundingSet = "CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW";
            AmbientCapabilities = "CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW";
            ReadWritePaths = [ "/etc/resolv.conf" ];
            SupplementaryGroups = [ "resolvconf" ];
            StateDirectory = "cloudflare-warp";
            RuntimeDirectory = "cloudflare-warp";
            LogsDirectory = "cloudflare-warp";
            Restart = "always";
            ProtectProc = "invisible";
            ProcSubset = "pid";
            InaccessiblePaths = [ "/sys/class/power_supply" ];
          };
        };

        systemd.user.service.warp-taskbar = lib.mkIf config.taskbar {
          Unit = {
            Description = "Cloudflare Zero Trust Client Taskbar";
            PartOf = [ "graphical-session.target" ];
          };
          Install.WantedBy = [ "graphical-session.target" ];
          Service = {
            Type = "dbus";
            BusName = "com.cloudflare.WarpTaskbar";
            ExecStart = "${package}/bin/warp-taskbar";
            Environment = [ "LD_LIBRARY_PATH=${package}/lib/warp/lib" ];
            Restart = "always";
            RestartSec = 5;
          };
        };

        install.modules.nixos =
          { config, lib, ... }:
          let
            cfg = args.config.install.getWrapperConfig config;
          in
          {
            config = lib.mkIf cfg.enable {
              networking.iproute2.enable = true;
              environment.etc."xdg/mimeapps.list".text = ''
                [Default Applications]
                x-scheme-handler/com.cloudflare.warp=com.cloudflare.warp.desktop;
              '';
            };
          };
      };
    };
}

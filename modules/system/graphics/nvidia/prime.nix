{ ... }:
{
  flake.aspects =
    { aspects, ... }:
    {
      nvidia-prime = {
        includes = [ aspects.nvidia-base ];

        nixos =
          { pkgs, ... }:
          {
            hardware.nvidia = {
              modesetting.enable = true;
              open = false;
              prime = {
                sync.enable = false;
                offload.enable = true;
                offload.enableOffloadCmd = true;
              };

            };
            hardware.graphics.extraPackages = with pkgs; [
              libva
              libva-vdpau-driver
              intel-media-driver
            ];
          };
      };
    };
}

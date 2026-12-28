{ inputs, ... }:
{
  flake.aspects =
    { ... }:
    {
      svalboard = {
        nixos =
          { ... }:
          {
            users.extraGroups.plugdev.members = [ inputs.self.context.adminUser ];
            users.extraGroups.dialout.members = [ inputs.self.context.adminUser ];
            services.udev.extraRules = ''
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="404[4-9a-d]", MODE="0660", GROUP="plugdev", TAG+="uaccess"
            '';
          };
        homeManager = { ... }: { };
      };
    };
}

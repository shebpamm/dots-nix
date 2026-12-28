{ inputs, ... }:
{
  flake.aspects =
    { ... }:
    {
      svalboard = {
        nixos =
          { ... }:
          {
            imports = [ inputs.self.wrappers.keybard.install ];

            wrappers.keybard = {
              enable = true;
              deviceUsers = [ inputs.self.context.adminUser ];
            };
          };
      };
    };
}

{ inputs, ... }:
{
  flake.aspects =
    { ... }:
    {
      cloudflare-one = {
        nixos =
          { ... }:
          {
            imports = [ inputs.self.wrappers.cloudflare-one.install ];

            wrappers.cloudflare-one = {
              enable = true;
              taskbar = true;
            };
          };
      };
    };
}

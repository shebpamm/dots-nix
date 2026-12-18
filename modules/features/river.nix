{ ... }:
{
  flake.aspects = { ... }: {
    river = {
      nixos =
        { ... }:
        {
        };
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [ pkgs.river ];
        };
    };
  };
}

{ inputs, ... }:
{
  flake-file.inputs.pls.url = "github:shebpamm/pls";
  flake.aspects = { ... }: {
    pls = {
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [ inputs.pls.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        };
    };
  };
}

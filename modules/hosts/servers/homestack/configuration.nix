{ ... }:
{
  flake.aspects =
    { aspects, ... }:
    {
      homestack = {
        includes = [
          aspects.server
          aspects.homeassistant-server
        ];

        nixos = {
          system.stateVersion = "23.11";
          networking.hostName = "homestack";
        };
        terraform = { };
      };
    };
}

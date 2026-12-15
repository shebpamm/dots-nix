{ ... }:
{
  flake.aspects =
    { aspects, ... }:
    {
      homeassistant-server = {
        includes = [ aspects.docker ];

        nixos =
          { ... }:
          {
            virtualisation.oci-containers.backend = "docker";

            virtualisation.oci-containers.containers.homeassistant = {
              image = "ghcr.io/home-assistant/home-assistant:2026.12.2";
              autoStart = true;
              ports = [
                "8123:8123"
                "21063:21063"
              ];
              volumes = [
                "/var/lib/homeassistant:/config"
                "/etc/localtime:/etc/localtime:ro"
              ];
            };
          };
      };
    };
}

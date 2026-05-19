let
  pkgs = import <nixpkgs> {
    overlays = [
      (_final: prev: {
        python3 = prev.python3Minimal;
      })
    ];
  };
  arionEval = import ./src/nix/eval-composition.nix {
    inherit pkgs;
    uid = "1000";
    modules = [
      /*
        {
            nixpkgs.overlays = [
              (_final: prev: {
                python3 = prev.python3Minimal;
              })
            ];
        }
      */
      (
        { lib, pkgs, ... }:
        {
          project.name = "postgresql";
          services.postgresql-container = {
            nixos.useSystemd = true;
            nixos.configuration = {
              systemd.oomd.enable = false;
              boot.tmp.useTmpfs = true;
              networking.useDHCP = false;
              services.nscd.enable = false;
              system.nssModules = lib.mkForce [ ];

              services.postgresql.enable = true;
              services.postgresql.enableTCPIP = true;
              services.postgresql.authentication = ''
                local all all trust
                host all all 0.0.0.0/0 trust
                host all all ::0/0 trust
              '';

              system.stateVersion = "26.05";
            };
            # host:container
            service.ports = [ "5432:5432" ];
            service.useHostStore = false;
          };
        }
      )
    ];
  };
in
arionEval
#.config
# .out.dockerComposeYaml
#arionEval.config.services.postgresql-container.build.image

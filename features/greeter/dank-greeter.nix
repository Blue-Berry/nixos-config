{ inputs, ... }: {
  dendritic.nixos.commonSystem = (
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.nixosModules.greeter.dankGreeter;
      # Needed to fix a bug when starting dms-greeter (should remove when fixed)
      niriGreeterConfig = ''
        hotkey-overlay {
          skip-at-startup
        }

        environment {
          DMS_RUN_GREETER "1"
        }

        gestures {
          hot-corners {
            off
          }
        }

        layout {
          background-color "#000000"
        }
      '';
    in
    {
      imports = [
        inputs.dank-greeter.nixosModules.default
      ];

      options.nixosModules.greeter.dankGreeter = {
        compositor = lib.mkOption {
          type = lib.types.str;
          default = "niri";
          description = "Compositor to use (niri, hyprland, sway)";
        };

        username = lib.mkOption {
          type = lib.types.str;
          default = "liam";
          description = "Username for greeter config home";
        };
      };

      config = {
        programs.dms-greeter = {
          enable = true;
          compositor = {
            name = cfg.compositor;
            customConfig = lib.mkIf (cfg.compositor == "niri") niriGreeterConfig;
          };
          configHome = "/home/${cfg.username}";
          logs = {
            save = true;
            path = "/tmp/dms-greeter.log";
          };
        };
      };
    }
  );
}

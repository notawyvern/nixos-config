{
  inputs,
  config,
  ...
}:
let
  config.flake.user = user;
in
{
  imports = [ inputs.preservation.nixosModules.preservation.default ];
  preservation = {
    enable = true;
    preserveAt."/persist" = {
      users.${user}.directories.directory = ".";
      directories = [
        "/etc/nixos"
        "/var/lib/NetworkManager"
        "/var/lib/bluetooth"
        "/var/lib/sops-nix"
        "/var/lib/power-profiles-daemon"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/timers"
        "/var/log"
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        {
          directory = "/var/lib/sbctl";
          inInitrd = true;
        }
      ];

      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }

        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
      ];
    };
  };
}

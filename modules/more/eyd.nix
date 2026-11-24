{
  inputs,
  config,
  ...
}:
let
  user = config.flake.user;
in
{
  flake.nixosModules.eyd = { config, ... }: {
    imports = [ inputs.eyd.nixosModules.default ];

    # the actual configuration
    boot.initrd.eyd = {
      enable = true;
      retain = 3;
      keep = [
        # defaultKeep retains
        # vital paths by default
        config.users.users.${user}.home

        "/var/lib/sbctl"
        "/var/lib/sops-nix/key.txt"
        "/var/lib/bluetooth"
        "/var/lib/logrotate.status"
        "/var/lib/NetworkManager"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/timers"

        "/var/log/btmp"
        "/var/log/journal"
        "/var/log/lastlog"
        "/var/log/wtmp"
      ];
    };
  };
}

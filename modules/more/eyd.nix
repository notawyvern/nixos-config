{
  inputs,
  config,
  ...
}:
let
  user = config.flake.user;
in
{
  flake.nixosModules.eyd =
    { config, ... }:
    {
      imports = [ inputs.eyd.nixosModules.default ];
      boot.initrd.eyd = {
        enable = true;
        retain = 3;
        keep = [
          # eyd saves vital paths like
          # "/etc/machine-id" anyhow
          config.users.users.${user}.home
          "/var/lib/bluetooth"
          "/var/lib/sbctl"
          "/var/lib/sops-nix"
          "/var/lib/logrotate.status"
          "/var/lib/NetworkManager"
          "/var/lib/private/yggdrasil"
          "/var/lib/systemd/timers"

          "/var/log/btmp"
          "/var/log/journal"
          "/var/log/lastlog"
          "/var/log/wtmp"
        ];
      };
    };
}

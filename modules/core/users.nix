{ config, ... }:
let
  user = config.flake.user;
in
{
  flake.nixosModules.users =
    { config, ... }:
    {
      users = {
        mutableUsers = false;
        users = {
          ${user} = {
            isNormalUser = true;
            hashedPasswordFile = config.sops.secrets.user_password.path;
            extraGroups = [
              "wheel"
              "networkmanager"
            ];
          };
        };
      };

      security = {
        sudo.enable = false;
        sudo-rs = {
          enable = true;
          execWheelOnly = true;
        };
      };
    };
}

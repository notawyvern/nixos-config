{ self, inputs, ... }:
{
  imports = [
    inputs.home-manager.flakeModules.home-manager
  ];

  systems = [ "x86_64-linux" ];

  flake.nixosConfigurations.nixos = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.flake-parts.flakeModules.flakeModules

      {
        networking.hostName = "nixos";

        /*
          Pinned stateful data for compatibility; doesn't determine
          system version. To safely change it read the release notes.
        */
        system.stateVersion = "25.11"; # Did you read the comment?

        imports = with self.nixosModules; [
          # (core/homemgr) for a full desktop
          hardware-desktop
          loginmanager
          homemgr
          audio
          boot
          sopsnix
          locale
          services # no specific file, scattered
          network
          packagemanager
          users

          # lacking (more) would change nixos,
          # but the desktop might still work
          zram
          kmscon
          eraseyourdarlings
          stylix
        ];
      }
    ];
  };
}

{
  inputs,
  ...
}:

{
  flake.nixosModules.services = {
    programs.dconf.enable = true;
    services = {
      gvfs.enable = true; # trash support
      oo7.enable = true;
    };
  };

  flake.homeModules.guiapps =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
      opentubex = inputs.opentubex.packages.${system}.opentubex;
    in
    {
      # non-configured apps

      home.packages =
        (with pkgs; [
          # file manager
          lxqt.pcmanfm-qt
          lxqt.lxqt-archiver
          p7zip # archiver's file extensions

          # desktop utils
          qalculate-qt
          lxqt.qps

          # media and virtualisation
          lxqt.pavucontrol-qt
          mpc-qt
        ])
        ++ [
          opentubex
          pkgs-unstable.photocraft
        ];

      # configured apps

      xdg.configFile =
        let
          toml = pkgs.formats.toml { };
          ini = pkgs.formats.ini { };
        in
        {
          qps = {
            target = "qps/qps.conf";
            force = true;
            source = ini.generate "qps.conf" {
              General.flags = "ExitOnClose, SavePos, infobar, cpubar, loadgraph, loadicon, selectpids, tree, hostname, service";
            };
          };
          pcmanfm-qt = {
            target = "pcmanfm-qt/default/settings.conf";
            force = true;
            source = toml.generate "settings.conf" {
              System = {
                Archiver = "lxqt-archiver";
                Terminal = "foot";
              };
            };
          };
        };

      programs.sioyek = {
        enable = true;
        config = {
          should_load_tutorial_when_no_other_file = "0";
        };
      };

      programs.imv = {
        enable = true;
        settings.binds = {
          # unlinke for aliases,
          # these aren't default
          n = "next";
          p = "prev";
        };
      };

      programs.foot = {
        enable = true;
        settings.main.shell = "${pkgs.fish}/bin/fish";
      };

      programs.vscodium = {
        enable = true;
        package = pkgs.vscodium;
        mutableExtensionsDir = false;
        argvSettings = {
          locale = "pt-br";
          password-store = "basic"; # to keep login credentials
          enable-crash-reporter = false; # hides error expecting writable argv.json
        };
        profiles.default = {
          extensions = with pkgs.vscode-extensions; [
            vscodevim.vim
            ms-ceintl.vscode-language-pack-pt-br
            github.vscode-pull-request-github
          ];
          userSettings = {
            "git.autofetch" = true;
          };
        };
      };
    };
}

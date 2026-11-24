{
  inputs,
  ...
}:

{
  flake.nixosModules.services = {
    services.gvfs.enable = true; # trash support
    programs.dconf.enable = true;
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
          qpdfview
          qalculate-qt
          lxqt.qps

          # media and virtualisation
          lxqt.pavucontrol-qt
          mpc-qt
        ])
        ++ [
          opentubex
          (inputs.wrappers.lib.wrapPackage {
            inherit pkgs;
            package = pkgs-unstable.photocraft;

            # for photocraft's file chooser
            runtimeInputs = [ pkgs.zenity ];
          })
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
          qpdfview = {
            target = "qpdfview/qpdfview.conf";
            force = true;
            source = toml.generate "qpdfview.conf" {
              mainWindow.restorePerFileSettings = true;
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

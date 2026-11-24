{
  self,
  inputs,
  ...
}:

{
  flake.nixosModules.homemgr = {
    imports = [ inputs.home-manager.nixosModules.default ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.crh = {
        imports = with self.homeModules; [
          home
          mangowm
          mango-core
          cliapps
          guiapps
          artixgames
          zenbrowser
          webapps
        ];
      };
    };
  };

  flake.homeModules.home =
    {
      lib,
      config,
      ...
    }:
    {
      programs.home-manager.enable = true;
      home = {
        username = "crh";
        homeDirectory = "/home/crh";
        # Pinned stateful data for compatibility;
        # doesn't determine version of packages.
        #
        # To safely change it read the release notes.
        stateVersion = "25.11"; # Did you read the comment?
      };

      xdg.userDirs = {
        enable = true;
        setSessionVariables = true;
        createDirectories = true;

        desktop = "${config.home.homeDirectory}/Área de Trabalho";
        documents = "${config.home.homeDirectory}/Documentos";
        download = "${config.home.homeDirectory}/Downloads";
        music = "${config.home.homeDirectory}/Música";
        pictures = "${config.home.homeDirectory}/Imagens";
        publicShare = "${config.home.homeDirectory}/Público";
        templates = "${config.home.homeDirectory}/Modelos";
        videos = "${config.home.homeDirectory}/Vídeos";
        projects = null;
      };

      xdg = {
        autostart.readOnly = true;
        desktopEntries =
          lib.genAttrs
            [
              "htop"
              "vim"
              "footclient"
              "foot-server"
              "pcmanfm-qt-desktop-pref"
              "cups"
            ]
            (name: {
              inherit name;
              noDisplay = true;
            });
        mimeApps =
          let
            handlers =
              lib.genAttrs [
                "image/jpeg"
                "image/png"
              ] (_: "imv-dir.desktop")
              // lib.genAttrs [
                "application/x-code-workspace"
                "text/plain"
                "inode/directory"
              ] (_: "gvim.desktop");
          in
          {
            enable = true;
            defaultApplications = handlers;
            associations.added = handlers;
          };
      };
    };

}

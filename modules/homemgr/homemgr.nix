{
  self,
  config,
  inputs,
  ...
}:
let
  user = config.flake.user;
in
{
  flake.nixosModules.homemgr = {
    imports = [ inputs.home-manager.nixosModules.default ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users."${user}" = {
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
        # Pinned stateful data for compatibility;
        # doesn't determine version of packages.
        #
        # To safely change it read the release notes.
        stateVersion = "25.11"; # Did you read the comment?
      };

      xdg.userDirs = with config.home; {
        enable = true;
        setSessionVariables = true;
        createDirectories = true;

        desktop = "${homeDirectory}/Área de Trabalho";
        documents = "${homeDirectory}/Documentos";
        download = "${homeDirectory}/Downloads";
        music = "${homeDirectory}/Música";
        pictures = "${homeDirectory}/Imagens";
        publicShare = "${homeDirectory}/Público";
        templates = "${homeDirectory}/Modelos";
        videos = "${homeDirectory}/Vídeos";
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

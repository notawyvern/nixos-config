{
  inputs,
  config,
  ...
}:
{
  flake.homeModules.webapps =
    { pkgs, lib, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      webapp-run = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = inputs.zen-browser.packages.${system}.default;
        flags = {
          "-P" = "webapps";
          "--new-window" = true;
        };
      };
    in
    {
      xdg.desktopEntries =
        lib.mapAttrs
          (name: url: {
            inherit name;
            exec = "${lib.getExe webapp-run} ${url}";
          })
          {
            ProtonMail = "https://mail.proton.me/";
            Koofr = "https://app.koofr.net/app";
            ChatGPT = "https://chatgpt.com/";
            Spotify = "https://open.spotify.com/";
          };
      programs.zen-browser = {
        profiles.webapps = {
          id = 1;
          extensions = {
            force = true;
            packages = with pkgs.nur.repos.rycee.firefox-addons; [
              ublock-origin
            ];
            settings."uBlock0@raymondhill.net" = {
              force = true;
              settings = {
                selectedFilterLists = config.flake.ublock-lists;
              };
            };
          };
          settings =
            lib.genAttrs [
              "zen.window-sync.enabled" # tab separation for webapps
              "signon.rememberSignons"
              "zen.view.compact.show-sidebar-and-toolbar-on-hover"
              "browser.shell.checkDefaultBrowser"
              "privacy.userContext.enabled"
              "browser.translations.enable"
              "places.history.enabled" # disables history
            ] (_: false)
            // lib.genAttrs [
              "zen.view.compact.enable-at-startup"
              "zen.welcome-screen.seen"
            ] (_: true)
            // {
              # 0s and 1s are not booleans
              "intl.locale.requested" = "pt-BR"; # profile language
              "permissions.default.desktop-notification" = 1;
              "zen.theme.content-element-separation" = 0;
              "extensions.autoDisableScopes" = 0; # auto enable adblock
              "browser.startup.page" = 1; # don't open previous tabs
            };
        };
      };
      stylix.targets.zen-browser.profileNames = lib.mkAfter [
        "webapps"
      ];
    };
}

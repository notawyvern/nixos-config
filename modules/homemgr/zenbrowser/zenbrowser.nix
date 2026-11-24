{
  inputs,
  config,
  ...
}:
{
  flake.homeModules.zenbrowser = { pkgs, lib, ... }: {
    imports = [ inputs.zen-browser.homeModules.default ];
    programs.zen-browser = {
      enable = true;
      profiles.default = {
        isDefault = true;
        search = {
          force = true;
          default = "brave";
          engines = {
            brave = {
              name = "Brave";
              urls = [
                { template = "https://search.brave.com/search?q={searchTerms}"; }
                {
                  template = "https://search.brave.com/api/suggest?q={searchTerms}";
                  type = "application/x-suggestions+json";
                }
              ];
              iconMapObj."16" =
                "https://cdn.search.brave.com/serp/v3/_app/immutable/assets/favicon-16x16.nT_pLL7v.png";
              definedAliases = [ "@brave" ];
            };
          };
        };
        extensions = {
          force = true;
          packages = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin
            bitwarden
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
            "browser.urlbar.showSearchSuggestionsFirst" # history before query
            "signon.rememberSignons" # rather bitwarden
            "identity.fxaccounts.enabled" # no sync in ui
            "browser.shell.checkDefaultBrowser"
            "privacy.userContext.enabled"
            "browser.translations.enable"
          ] (_: false)
          // lib.genAttrs [
            "browser.search.suggest.enabled"
            "dom.security.https_only_mode"
            "zen.welcome-screen.seen"
          ] (_: true)
          // {
            # 0s and 1s are not booleans
            "intl.locale.requested" = "pt-BR";
            "network.trr.mode" = 2; # dns over https
            "browser.startup.page" = 1; # don't open previous tabs
            "extensions.autoDisableScopes" = 0; # auto enable extensions
          };
        bookmarks = {
          force = true;
          settings = [
            {
              name = "Pessoal";
              toolbar = true;
              bookmarks = [
                {
                  name = "edX";
                  url = "https://edx.org/";
                }
                {
                  name = "GitHub";
                  url = "https://github.com/";
                }
              ];
            }
            {
              name = "Animes";
              toolbar = true;
              bookmarks = [
                {
                  name = "AniBunker";
                  url = "https://anibunker.com/";
                }
                {
                  name = "Anikoto";
                  url = "https://anikoto.net/";
                }
                {
                  name = "Animes Digital";
                  url = "https://animesdigital.org/";
                }
                {
                  name = "AnimesOnline";
                  url = "https://animesonline.io/";
                }
                {
                  name = "Anroll";
                  url = "https://www.anroll.cc/";
                }
                {
                  name = "MAL";
                  url = "https://myanimelist.net/";
                }
                {
                  name = "MangaFire";
                  url = "https://mangafire.to/";
                }
              ];
            }
            {
              name = "Utilidades";
              toolbar = true;
              bookmarks = [
                {
                  name = "Anna’s Archive";
                  url = "https://annas-archive.gl/";
                }
                {
                  name = "ArchWiki";
                  url = "https://wiki.archlinux.org/";
                }
                {
                  name = "Jitsi Meet";
                  url = "https://meet.jit.si/";
                }
                {
                  name = "URLVoid";
                  url = "https://www.urlvoid.com/";
                }
                {
                  name = "Wayback Machine";
                  url = "https://web.archive.org/";
                }
                {
                  name = "YOPmail";
                  url = "https://yopmail.com/en/";
                }
              ];
            }
          ];
        };
      };
    };
    stylix.targets.zen-browser.profileNames = lib.mkAfter [
      "default"
    ];
  };
}

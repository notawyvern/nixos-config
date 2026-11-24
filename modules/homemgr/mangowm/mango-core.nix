{
  inputs,
  ...
}:

let
  wrapPackage = inputs.wrappers.lib.wrapPackage;
  wallpaper = inputs.wallpaper;
in
{
  flake.homeModules.mango-core =
    {
      pkgs,
      lib,
      ...
    }:
    let
      packages = lib.mapAttrs (_: attrs: wrapPackage (attrs // { inherit pkgs; })) {
        wlsunset = {
          package = pkgs.wlsunset;
          flags = {
            "-S" = "5:00";
            "-s" = "18:00";
            "-T" = "6500";
            "-t" = "2800";
          };
        };

        wawa = {
          package = pkgs.wawa;
          args = [
            "stretch"
            "${wallpaper}"
          ];
        };
      };
    in
    {
      options.mango-core = lib.mapAttrs (
        _: _:
        lib.mkOption {
          type = lib.types.package;
          readOnly = true;
        }
      ) packages;

      config = {
        mango-core = packages;
        home.packages = lib.mkAfter (lib.attrValues packages);

        # menu to run programs
        programs.tofi = {
          enable = true;
          settings = {
            history = false;
            prompt-text = ''" "'';
            hide-cursor = true;
            drun-launch = true;
            font-size = lib.mkForce 22;

            # fullscreen mode
            width = "100%";
            height = "100%";
            border-width = 0;
            outline-width = 0;
          };
        };

        # notification service
        services.mako = {
          enable = true;
          settings.anchor = "top-center";
        };

        programs.waybar = {
          enable = true;
          settings.bar = {
            layer = "top";
            position = "top";
            margin = "9 9 0 9";

            modules-left = [ "mango/workspaces" ];
            modules-center = [ "clock" ];
            modules-right = [
              "battery"
              "network"
              "wireplumber"
            ];

            "mango/workspaces" = {
              on-click = "activate";
              hide-empty = true;
            };

            clock = {
              format = "{:%d/%m/%Y, %H:%M}h";
              tooltip = false;
            };

            battery = {
              format = "{icon} {capacity}%";
              format-icons = [
                ""
                ""
                ""
                ""
                ""
              ];
              tooltip = false;
            };

            network = with pkgs; {
              format-disconnected = "󰪎 offline";
              format-ethernet = " {ifname}";
              format-wifi = "{icon} {signalStrength}%";
              format-icons = [
                "󰤟"
                "󰤢"
                "󰤥"
                "󰤨"
              ];
              on-click = "${networkmanagerapplet}/bin/nm-connection-editor";
              tooltip = false;
            };

            wireplumber = {
              format = "{icon} {volume}%";
              format-icons = [
                ""
                ""
                ""
              ];
              format-muted = " {volume}%";
              tooltip = false;
              scroll-step = 5.0;
              on-click = "${pkgs.lxqt.pavucontrol-qt}/bin/pavucontrol-qt";
              on-click-right = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            };
          };
          style = ''
            window#waybar {
            border-radius: 8px;
            }
          '';
        };
      };
    };
}

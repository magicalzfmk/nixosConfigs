# PATH: modules/features/hyprland.nix
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.hyprland = {pkgs, ...}: {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    # Enable standard desktop portals
    xdg.portal = {
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-hyprland];
    };
  };

  flake.homeModules.hyprland = {
    pkgs,
    lib,
    ...
  }: let
    # Retrieve noctalia package from the perSystem scope cleanly
    noctaliaExe = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.myNoctalia;
  in {
    home.packages = with pkgs; [
      hyprpaper # Wallpaper utility
      hyprlock # Screen locker
      hypridle # Idle management daemon
      pyprland # Extension manager/plugins for Hyprland
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      settings = {
        # Auto-start noctalia panel/launcher on login
        exec-once = [
          "${noctaliaExe}"
        ];

        monitor = [
          "eDP-1, 1920x1080@60.024, 0x0, 1.0"
        ];

        input = {
          kb_layout = "us,ru,ua";
          follow_mouse = 1;
          touchpad = {
            natural_scroll = true;
            tap-to-click = true;
          };
        };

        general = {
          gaps_in = 5;
          gaps_out = 10;
          "col.active_border" = "rgba(bd93f9ee)"; # Matching your Dracula accent
          "col.inactive_border" = "rgba(44475aaa)";
          layout = "dwindle";
        };

        decoration = {
          rounding = 10;
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
          };
        };

        # Bindings mapped closely to your Niri profile settings
        "\$mainMod" = "SUPER";
        bind = [
          "\$mainMod, T, exec, alacritty"
          "\$mainMod, Space, exec, ${noctaliaExe} ipc call launcher toggle"
          "\$mainMod, E, exec, nautilus"
          "\$mainMod, B, exec, firefox"
          "\$mainMod, X, exec, vscodium"
          "\$mainMod, Q, killactive,"
          "\$mainMod, G, fullscreen,"
          "\$mainMod, V, togglefloating,"

          # Focus moves
          "\$mainMod, H, movefocus, l"
          "\$mainMod, L, movefocus, r"
          "\$mainMod, K, movefocus, u"
          "\$mainMod, J, movefocus, d"

          # Workspaces switching
          "\$mainMod, 1, workspace, 1"
          "\$mainMod, 2, workspace, 2"
          "\$mainMod, 3, workspace, 3"
          "\$mainMod, 4, workspace, 4"
          "\$mainMod, 5, workspace, 5"
          "\$mainMod, 6, workspace, 6"
          "\$mainMod, 7, workspace, 7"
          "\$mainMod, 8, workspace, 8"
          "\$mainMod, 9, workspace, 9"
          "\$mainMod, 0, workspace, 10"

          # Move active to workspace
          "\$mainMod SHIFT, 1, movetoworkspace, 1"
          "\$mainMod SHIFT, 2, movetoworkspace, 2"
          "\$mainMod SHIFT, 3, movetoworkspace, 3"
          "\$mainMod SHIFT, 4, movetoworkspace, 4"
          "\$mainMod SHIFT, 5, movetoworkspace, 5"
          "\$mainMod SHIFT, 6, movetoworkspace, 6"
          "\$mainMod SHIFT, 7, movetoworkspace, 7"
          "\$mainMod SHIFT, 8, movetoworkspace, 8"
          "\$mainMod SHIFT, 9, movetoworkspace, 9"
          "\$mainMod SHIFT, 0, movetoworkspace, 10"
        ];

        # Audio and Brightness buttons control
        bindle = [
          ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-"
          ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86MonBrightnessUp, exec, brightnessctl --class=backlight set +10%"
          ", XF86MonBrightnessDown, exec, brightnessctl --class=backlight set 10%-"
        ];
      };
    };
  };
}

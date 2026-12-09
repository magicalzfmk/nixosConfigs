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

    # ---- Lua helpers -------------------------------------------------
    # mkLuaInline emits the string verbatim as a Lua expression.
    lua = lib.generators.mkLuaInline;

    # hl.dsp.<name>  (dispatcher expression)
    dsp = expr: lua "hl.dsp.${expr}";

    # hl.dsp.exec_cmd("<cmd>")  (builtins.toJSON gives a safely quoted string)
    exec = cmd: dsp "exec_cmd(${builtins.toJSON cmd})";

    # hl.bind("<keys>", <dispatcher>[, <opts>])
    bind = keys: dispatcher: {
      _args = [keys dispatcher];
    };
    bindOpts = keys: dispatcher: opts: {
      _args = [keys dispatcher opts];
    };

    # Workspace switching / moving: SUPER + [1-9,0] and SUPER + SHIFT + [1-9,0]
    workspaceBinds = lib.concatMap (i: let
      key = toString (lib.mod i 10); # 10 -> key 0
      ws = toString i;
    in [
      (bind "SUPER + ${key}" (dsp "focus({ workspace = ${ws} })"))
      (bind "SUPER + SHIFT + ${key}" (dsp "window.move({ workspace = ${ws} })"))
    ]) (lib.range 1 10);

    # Volume / brightness keys (work on lockscreen, repeat when held)
    mediaOpts = {
      locked = true;
      repeating = true;
    };
    mediaBinds = [
      (bindOpts "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+") mediaOpts)
      (bindOpts "XF86AudioLowerVolume" (exec "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-") mediaOpts)
      (bindOpts "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") mediaOpts)
      (bindOpts "XF86MonBrightnessUp" (exec "brightnessctl --class=backlight set +10%") mediaOpts)
      (bindOpts "XF86MonBrightnessDown" (exec "brightnessctl --class=backlight set 10%-") mediaOpts)
    ];
  in {
    home.packages = with pkgs; [
      hyprpaper # Wallpaper utility
      hyprlock # Screen locker
      hypridle # Idle management daemon
      pyprland # Extension manager/plugins for Hyprland
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua"; # writes ~/.config/hypr/hyprland.lua

      # Each top-level attribute becomes an hl.<name>(...) call.
      settings = {
        monitor = {
          output = "eDP-1";
          mode = "1920x1080@60.024";
          position = "0x0";
          scale = 1;
        };

        # hl.config({ ... })
        config = {
          input = {
            kb_layout = "us,ru,ua";
            follow_mouse = 1;
            touchpad = {
              natural_scroll = true;
              tap_to_click = true;
            };
          };

          general = {
            gaps_in = 5;
            gaps_out = 10;
            col = {
              active_border = "rgba(bd93f9ee)"; # Matching your Dracula accent
              inactive_border = "rgba(44475aaa)";
            };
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
        };

        # Auto-start noctalia panel/launcher on login
        on = [
          {
            _args = [
              "hyprland.start"
              (lua ''
                function()
                  hl.exec_cmd(${builtins.toJSON noctaliaExe})
                end'')
            ];
          }
        ];

        # Bindings mapped closely to your Niri profile settings
        bind =
          [
            (bind "SUPER + T" (exec "alacritty"))
            (bind "SUPER + Space" (exec "${noctaliaExe} msg panel-toggle launcher"))
            (bind "SUPER + E" (exec "nautilus"))
            (bind "SUPER + B" (exec "firefox"))
            (bind "SUPER + X" (exec "vscodium"))
            (bind "SUPER + Q" (dsp "window.close()"))
            (bind "SUPER + G" (dsp "window.fullscreen()"))
            (bind "SUPER + V" (dsp "window.float({ action = \"toggle\" })"))

            # Focus moves
            (bind "SUPER + H" (dsp "focus({ direction = \"left\" })"))
            (bind "SUPER + L" (dsp "focus({ direction = \"right\" })"))
            (bind "SUPER + K" (dsp "focus({ direction = \"up\" })"))
            (bind "SUPER + J" (dsp "focus({ direction = \"down\" })"))
          ]
          ++ workspaceBinds
          ++ mediaBinds;
      };
    };
  };
}

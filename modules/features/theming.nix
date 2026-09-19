{inputs, ...}: {
  flake.nixosModules.theming = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      nordzy-cursor-theme
      dracula-icon-theme
    ];

    fonts.packages = with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
      dejavu_fonts
      cascadia-code
    ];
  };

  flake.homeModules.spicetify = {pkgs, ...}: let
    spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    programs.spicetify = {
      enable = true;

      # enabledExtensions = with spicePkgs.extensions; [
      #   adblock
      #   hidePodcasts
      #   shuffle
      # ];

      enabledCustomApps = with spicePkgs.apps; [
        marketplace
      ];

      # enabledSnippets = with spicePkgs.snippets; [
      #   rotatingCoverart
      #   pointer
      # ];

      # theme = spicePkgs.themes.fluent;
      # colorScheme = "dracula";
    };
  };

  flake.homeModules.theming = {
    pkgs,
    lib,
    ...
  }: {
    home.pointerCursor.enable = true;

    stylix = {
      enable = true;
      autoEnable = true;
      enableReleaseChecks = false;

      base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/dracula.yaml";
      polarity = "dark";

      cursor = {
        package = lib.mkDefault pkgs.nordzy-cursor-theme;
        name = lib.mkDefault "Nordzy-cursors";
        size = lib.mkDefault 12;
      };

      targets = {
        alacritty.enable = true;
        gtk.enable = true;
        gnome.enable = true;
        neovim.enable = true;

        hyprland.enable = false;
        waybar.enable = false;
        starship.enable = false;
        vscode.profileNames = ["Default"];
      };

      fonts = {
        sizes = {
          applications = 10;
          desktop = 10;
          popups = 10;
          terminal = 10;
        };

        sansSerif = {
          package = pkgs.dejavu_fonts;
          name = "DejaVu Sans";
        };
        serif = {
          package = pkgs.dejavu_fonts;
          name = "DejaVu Serif";
        };
        monospace = {
          package = pkgs.cascadia-code;
          name = "Cascadia Mono";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
      };
    };
  };
}

{
  self,
  inputs,
  ...
}: let
  system = "x86_64-linux";

  mkStable = import inputs.stablepkgs {
    inherit system;
    config.allowUnfree = true;
  };
in {
  # Single source of truth for everything Home Manager related on this host.
  flake.homeModules.laptopHPProfile = {
    imports =
      [
        inputs.stylix.homeModules.stylix
        inputs.spicetify-nix.homeManagerModules.default
      ]
      ++ (with self.homeModules; [
        zfmk
        git
        neovim
        theming
        terminal
        hyprland
        spicetify
      ]);
  };

  # Standalone build:  nh home switch
  #                    home-manager switch --flake .#zfmk
  flake.homeConfigurations.zfmk = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    extraSpecialArgs = {
      inherit inputs self;
      spkgs = mkStable;
    };
    modules = with self.homeModules; [
      laptopHPProfile
    ];
  };
}

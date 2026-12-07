{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.laptopHP = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      spkgs = import inputs.stablepkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      allowUnfree = true;
    };
    modules = with self.nixosModules; [
      # Modules
      laptopHPConfig
      laptopHPHardware
      zfmk
      niri
      hyprland
      flatpak
      games
      neovim
      nh
      theming
      terminal
      # vm

      # Utilities
      desktopUtils
      codingUtils
      extraUtils
      niriUtils
    ];
  };
}

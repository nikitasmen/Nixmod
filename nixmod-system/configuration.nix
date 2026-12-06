# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./nvidia-configuration.nix
    # Import all modular configurations (unixkit.nix via flake's unixkitModule)
    ./modules
  ];

  # Overlays (e.g. to patch packages)
  nixpkgs.overlays = [
    (import ./overlays/flameshot.nix)
    (import ./overlays/tlauncher.nix)
    (import ./overlays/discord.nix)
  ];

  # Package lists live in modules/**/<module>.packages.json, the single source of truth that
  # nixmod-gui edits. Modules load theirs with `nixmod.readPackages ./x.packages.json`.
  _module.args.nixmod.readPackages = file:
    map (p: lib.attrByPath (lib.splitString "." p.name)
      (throw "${baseNameOf (toString file)}: '${p.name}' is not a package in nixpkgs") pkgs)
      (lib.importJSON file).packages;

  # Use flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Same policy as `nixmod.sh clean`, but automatic; hardlink duplicate store files
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}

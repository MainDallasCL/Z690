# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  lib,
  config,
  pkgs,
  pkgs-unstable,
  ...
}: {
  # You can import other home-manager modules here
  imports = [
    #../vscode.nix
    # Looking for a different config...
    #../ryan4yin-niri-config
  ];
  programs.fish.enable = true;

  home = {
    username = "dallas";
    homeDirectory = "/home/dallas";
  };

  home.activation = {
    createDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p \
        ${config.home.homeDirectory}/.minecraft \
        ${config.home.homeDirectory}/.sklauncher \
        ${config.home.homeDirectory}/.openjfx \
    '';
  };

  # Add stuff for your user as you see fit:
  home.packages = with pkgs; [
    #gnomeExtensions.gjs-osk
    pkgs-unstable.discord
    qbittorrent
    vlc
  ];
  programs = {
    neovim.enable = true;
    pyradio.enable = true;
    firefox.enable = true;
  };

  # Enable home-manager and git
  programs.home-manager.enable = true;
  programs.git.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}


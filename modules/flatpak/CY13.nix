{ ... }:
{

  imports = [
    ./enable.nix
  ];

  services.flatpak.packages = [
    { appId = "com.discordapp.Discord"; origin = "flathub";  }
  ];
}

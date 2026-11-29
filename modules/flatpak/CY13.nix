{ ... }:
{

  imports = [
    ./enable.nix
  ];

  services.flatpak.packages = [
    { appId = "at.vintagestory.VintageStory"; origin = "flathub";  }
  ];
}

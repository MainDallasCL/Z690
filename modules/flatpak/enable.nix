{
  lib, ...
}: {
  services.flatpak.enable = true;
  services.flatpak.update.onActivation = true;

  services.flatpak.remotes = lib.mkOptionDefault [
    {
      name = "hero-persson";
      location = "https://hero-persson.github.io/unmojang-flatpak/index.flatpakrepo";
    }
    {
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }
  ];
}

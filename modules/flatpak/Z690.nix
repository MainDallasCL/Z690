{ ... }:
{

  imports = [
    ./enable.nix
  ];

  services.flatpak.packages = [
    { appId = "org.unmojang.FjordLauncher"; origin = "hero-persson";  }
    { appId = "org.kde.Platform/x86_64/6.10"; origin = "flathub";  }
    { appId = "com.github.tchx84.Flatseal"; origin = "flathub";  }
    { appId = "org.vinegarhq.Sober"; origin = "flathub";  }
    { appId = "at.vintagestory.VintageStory"; origin = "flathub";  }
  ];

  services.flatpak.overrides = {
    "org.unmojang.FjordLauncher" = {
      Context = {
        filesystems = [ "/mnt/RAID/SHARED/JavaDepot/:ro" ];
      };
    };
  };
}

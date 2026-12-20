let
  mod = name: ../modules + "/${name}";
in {
  imports = map mod [
    # NixOS specific things
    "nixpkgs.nix"

    # Partitions
    "partitions/Z690-partitions.nix"

    # Hardware
    "nvidia.nix"

    # Peripherals
    "BENQ.nix"
    "M2070.nix"
#    "88x2bu.nix"

    # Bootloader and Kernel
    "systemd-boot.nix"
    "kernel.nix"

    # Operating System
    "kexec.nix"
    "swap.nix"
    "locale.nix"
    "keyboard.nix"
    "sound.nix"
    "networking.nix"
    "ssh.nix"
    "sunshine.nix"
    "traffic.nix"

    # User space
    "users.nix"
    "plasma.nix"
#    "niri.nix"
#    "nixarchy.nix"
    "applications.nix"
    "nixflix.nix"
    "flatpak/Z690.nix"
#    "freenet.nix"
    "steam.nix"
    "QPlus-share.nix"
    "local-llm.nix"

    # Virtual Machines
    "virt-manager.nix"
    "vm-cpu-isolate.nix"
    "looking-glass.nix"
    "nvidia-rebind.nix"

    # Sandboxed applications
    "sandboxed-apps"
  ];

  #virtualisation.vfioIsolate = {
  #  enable = true;
  #  vmName = "Win10Cracked";
  #  hostCpus = "12-15";
    # prepareCommand / releaseCommand: fill in from the vfio-isolate README
  #};


  system.stateVersion = "26.05";
}

{ pkgs, ... }:

{
  virtualisation.libvirtd.hooks.qemu."cpu-isolation" = pkgs.writeShellScript "cpu-isolation" ''
    # Restrict host to emulator/iothread cores (12-15) while the VM runs.
    # Matches the pinning in the domain XML (vCPUs 0-11, emulator+iothread 12-15).

    case "$1/$2" in
      prepare)
        systemctl set-property --runtime -- system.slice AllowedCPUs=12-15
        systemctl set-property --runtime -- user.slice   AllowedCPUs=12-15
        systemctl set-property --runtime -- init.scope   AllowedCPUs=12-15
        ;;
      release)
        systemctl set-property --runtime -- system.slice AllowedCPUs=0-15
        systemctl set-property --runtime -- user.slice   AllowedCPUs=0-15
        systemctl set-property --runtime -- init.scope   AllowedCPUs=0-15
        ;;
    esac
  '';
}

{ pkgs, ... }:

{
  virtualisation.libvirtd.hooks.qemu."cpu-isolation" = pkgs.writeShellScript "cpu-isolation" ''
    # libvirt qemu hook: $1 = domain name, $2 = operation.
    # VCPUs use 0-11; emulator and iothreads use 12-15. Keep the host on 12-15 while a VM runs.
    SYSTEMCTL=${pkgs.systemd}/bin/systemctl

    case "$2" in
      prepare)
        for slice in system.slice user.slice init.scope; do
          $SYSTEMCTL set-property --runtime -- "$slice" AllowedCPUs=12-15
        done
        ;;
      release)
        for slice in system.slice user.slice init.scope; do
          $SYSTEMCTL set-property --runtime -- "$slice" AllowedCPUs=
        done
        ;;
    esac
  '';
}

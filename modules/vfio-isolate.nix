{ config, lib, pkgs, ... }:

let
  cfg = config.virtualisation.vfioIsolate;

  vfio-isolate = pkgs.python3Packages.buildPythonApplication {
    pname = "vfio-isolate";
    version = "unstable";
    pyproject = true;

    src = pkgs.fetchFromGitHub {
      owner = "spheenik";
      repo = "vfio-isolate";
      rev = "master"; # pin to a commit once it works
      hash = "sha256-TYibCGMS1C8XnCXjX53AqdmRnuRSXk7HAONH6agyFDE="; # build once, paste the real hash from the error
    };

    build-system = [ pkgs.python3Packages.setuptools ];

    dependencies = with pkgs.python3Packages; [
      click
      psutil
    ];

    doCheck = false;
  };

  hookScript = pkgs.writeShellScript "libvirt-qemu-hook" ''
    export PATH=${lib.makeBinPath [ pkgs.systemd pkgs.coreutils vfio-isolate ]}:$PATH

    GUEST="$1"
    OP="$2"

    # libvirt runs this hook for every VM, so only act on ours.
    [ "$GUEST" = "${cfg.vmName}" ] || exit 0

    UNDO="/run/libvirt/qemu/vfio-isolate-$GUEST.undo"

    case "$OP" in
      prepare)
        if ! vfio-isolate -u "$UNDO" \
          cpuset-modify --cpus C${cfg.hostCpus} /system.slice \
          cpuset-modify --cpus C${cfg.hostCpus} /user.slice \
          irq-affinity mask C${cfg.guestCpus} \
          workqueue-affinity mask C${cfg.guestCpus} \
          kthread-affinity mask C${cfg.guestCpus}
        then
          # Roll back whatever did get applied, then stop libvirt from starting the VM.
          [ -e "$UNDO" ] && vfio-isolate restore "$UNDO"
          exit 1
        fi
        ;;

      release)
        if [ -e "$UNDO" ]; then
          vfio-isolate restore "$UNDO" || echo "vfio-isolate restore reported errors, see $UNDO" >&2
        fi

        # Safety net: an empty AllowedCPUs= resets each slice to all CPUs,
        # even if the journal was missing or a restore step failed.
        for unit in system.slice user.slice init.scope; do
          systemctl set-property --runtime -- "$unit" AllowedCPUs=
        done
#         ;;
    esac
  '';
in
{
  options.virtualisation.vfioIsolate = {
    enable = lib.mkEnableOption "CPU partitioning for VFIO guests via vfio-isolate";

    vmName = lib.mkOption {
      type = lib.types.str;
      default = "Win10Cracked";
      description = "Libvirt domain name that triggers the isolation.";
    };

    guestCpus = lib.mkOption {
      type = lib.types.str;
      default = "0-11";
      description = "CPUs given to the VM. Must match the vcpupin entries in the domain XML.";
    };

    hostCpus = lib.mkOption {
      type = lib.types.str;
      default = "12-15";
      description = "CPUs the host keeps while the VM runs. Must match emulatorpin in the domain XML.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ vfio-isolate ];

    virtualisation.libvirtd.hooks.qemu."vfio-isolate" = hookScript;
  };
}

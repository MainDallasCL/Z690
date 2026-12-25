{
  pkgs, ...
}:{
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  environment.systemPackages = with pkgs; [
    dnsmasq
    looking-glass-client
    #(pkgs.callPackage ../modules/lsw-gpu.nix { })
  ];
  networking.firewall.trustedInterfaces = [ "virbr0" ];
}

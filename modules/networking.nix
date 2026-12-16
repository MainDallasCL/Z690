{
  lib,
  ...
}:
{
  networking.networkmanager = {
    enable = true;
  };
  networking.useDHCP = false;
  networking.dhcpcd.enable = false;

  # Prevent DHCP/NetworkManager from overwriting local resolver
  networking = {
    nameservers = [ "127.0.0.1" "::1" ];
    networkmanager.dns = "none"; # omit if not using NetworkManager
  };

  services.resolved.enable = false;

  services.dnscrypt-proxy = {
    enable = true;
    settings = {
      listen_addresses = [ "127.0.0.1:53" "[::1]:53" ];
      ipv6_resolvers = true;
      require_dnssec = true;
      # Leave server_names unset to let dnscrypt-proxy auto-rank fast public resolvers,
      # or specify e.g. [ "cloudflare" "quad9-dnscrypt-ip4-filter-pri" ]
    };
  };

  services.tailscale = {
    enable = true;
    # Enable tailscale at startup

    # Stop Tailscale from overriding DNS with its own (MagicDNS) settings.
    extraSetFlags = [ "--accept-dns=false" ];

    # If you would like to use a preauthorized key
    #authKeyFile = "/run/secrets/tailscale_key";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
}

{ ... }:

{
  # 16261-16262: Project Zomboid dedicated server
  networking.firewall.allowedUDPPorts = [
    16261
    16262
  ];

  # Recommended for full-tunnel WireGuard (AllowedIPs = 0.0.0.0/0)
  networking.firewall.checkReversePath = "loose";
}

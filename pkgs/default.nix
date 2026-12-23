# Local packages, exposed as `overlays.default` and `packages.<system>` by the flake.
final: _prev: {
  # nixpkgs' openrgb doesn't yet support this MSI B850 board's i2c devices.
  openrgb-git = final.callPackage ./openrgb-git { };
  deezer-tui = final.callPackage ./deezer-tui/package.nix { };
  deezer-downloader = final.callPackage ./deezer-downloader/package.nix { };
  xrizer-git = final.callPackage ./xrizer-git { };
  rgb = final.callPackage ./rgb { };
  gpu-oc = final.callPackage ./gpu-oc { };
  # Keychron K2 HE firmware with Keychron RGB (OpenRGB); `k2he-flash` flashes it.
  k2he-flash = final.callPackage ./keychron-k2-he-firmware { };
}

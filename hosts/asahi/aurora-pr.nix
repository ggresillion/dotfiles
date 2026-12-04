# nixos-aurora with J504 (14" M3 MacBook Pro) display and GPU support, until
# it reaches channel-testing:
#   kernel: aurora-silicon/linux main, which has the J504 since #3114
#           (e8d93e48, takes over #2147) and the aurora.* M3 parameter
#           names since #3513 (5830dc4b)
#   aura:   aurora-silicon/aura#604 head (supersedes #290), on main, so it
#           carries the M3 RVBAR boot-loop fix (aura#312, for aura#231) and
#           the T8122 leakage fuse read (aura#369).
# Everything else (Mesa, firmware, services) stays on Aurora's pins and cache;
# only the kernel and aura build locally.
#
# Workaround 1 (see default.nix). Remove when aura#604 is merged and
# inputs.aurora's sources.json pins a kernel containing 5830dc4b and an aura
# containing #604: delete this file and import inputs.aurora directly in
# default.nix. That
# also drops the extra kernel options below (only needed because the PR
# kernel is newer than Aurora's vendored config snapshot) and lets the kernel
# and aura come from Aurora's binary cache again.
{ pkgs, src }:

let
  kernel = {
    commit = "42169a04154695428ae092e981bf88c936c7fe2c";
    version = "7.3.0";
    sha256 = "908053361f629bea56275e086e9deb78e5bc1a41c0a196fed4da5cb634c57b34";
    nix_hash = "sha256-kIBTNh9im+pWJ14Ibp3reOW8GkHAoZb+1NpctjTFezQ=";
  };
  aura = {
    commit = "d486f9593e0efa005d79b8cc05fa6d87fb05db52";
    sha256 = "39a708c727f564aa87040eb28ffa7d179825bda29c88f4835db4786edd450952";
    nix_hash = "sha256-OacIxyf1ZKqHBA6yj/p9F5glvaKciPSDXbR4bt1FCVI=";
  };
  auraSrc = pkgs.fetchurl {
    name = "aura-${aura.commit}.tar.gz";
    url = "https://codeload.github.com/aurora-silicon/aura/tar.gz/${aura.commit}";
    hash = aura.nix_hash;
  };
in
pkgs.runCommand "nixos-aurora-j504" { nativeBuildInputs = [ pkgs.jq ]; } ''
    cp -r ${src} $out
    chmod -R u+w $out
    cd $out

    jq --arg k ${kernel.commit} --arg kv ${kernel.version} \
       --arg ks ${kernel.sha256} --arg kh ${kernel.nix_hash} \
       --arg a ${aura.commit} --arg as ${aura.sha256} --arg ah ${aura.nix_hash} '
      ."kernel-aurora" += {
        commit: $k, version: $kv, sha256: $ks, nix_hash: $kh,
        source_url: "https://codeload.github.com/aurora-silicon/linux/tar.gz/\($k)",
        archive_root: "linux-\($k)" }
      | .aura += {
        commit: $a, sha256: $as, nix_hash: $ah,
        source_url: "https://codeload.github.com/aurora-silicon/aura/tar.gz/\($a)",
        archive_root: "aura-\($a)" }
      | del(.aura.release_tag)' sources.json > s.tmp && mv s.tmp sources.json

    # The vendored ALARM config is kept; only its recorded kernel commit moves.
    jq --arg k ${kernel.commit} \
      '.kernel_commit = $k | .config_upstream.kernel_commit = $k' \
      kernel/provenance.json > p.tmp && mv p.tmp kernel/provenance.json

    tar -xzf ${auraSrc} --strip-components=2 -O \
      aura-${aura.commit}/rust/Cargo.lock > locks/aura.Cargo.lock

    # The PR tree's asahi.config asks for options newer than the vendored
    # ALARM config snapshot (M4/M5 support); olddefconfig would leave them off.
    cat >> kernel/nixos.config <<'CFG'
  CONFIG_PCIE_APPLE_MSI=y
  CONFIG_APPLE_CENTAURI=m
  CONFIG_APPLE_CENTAURI_T6050=m
  CONFIG_APPLE_CENTAURI_T6050_WIFI=y
  CONFIG_BT_CENTAURI=m
  CONFIG_BT_HCICENTAURI=m
  CONFIG_DRM_ASAHI_G18=y
  CONFIG_DRM_ASAHI_M5=y
  CONFIG_BACKLIGHT_APPLE_DWI=m
  CONFIG_PHY_APPLE_T6050_DP=m
  CFG
''

{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  qmk,
  gcc-arm-embedded,
  writeShellApplication,
  dfu-util,
}:

# Keychron K2 HE (ANSI, wired) firmware, built from Keychron's QMK fork.
#
# Why not the stock firmware (v1.3.0 from Keychron Launcher): it does not
# advertise KC_FEATURE_KEYCHRON_RGB (VIA cmd 0xA2, bit 7), so OpenRGB's Keychron
# QMK controller skips the keyboard and `rgb` cannot reach it. The 2025q3
# branch builds with KEYCHRON_RGB_ENABLE, and still has keychron_common (Keychron
# Launcher protocol) and analog_matrix (HE settings, AnalogSense shim in
# ~/projects/keychron-analog).
#
# Keymap = upstream `keychron` keymap + the RGB key (top right) also taps F24,
# bound to `rgb next` in niri (modules/home/config/niri/binds.kdl).
#
# Flash: unplug, hold Esc while plugging in (or the reset button under the
# spacebar) to enter STM32 DFU, then run `k2he-flash`.
# Back to stock: Keychron Launcher > Firmware update.
# If Launcher offers a firmware update, declining keeps this build.
let
  keyboard = "keychron/k2_he/ansi";
  keymap = "f24";

  firmware = stdenvNoCC.mkDerivation {
    pname = "keychron-k2-he-firmware";
    version = "2025q3-unstable-2026-10-30";

    src = fetchFromGitHub {
      owner = "Keychron";
      repo = "qmk_firmware";
      rev = "57e682caa0a821e6de1b589e6f983f266151ab02"; # branch 2025q3
      fetchSubmodules = true;
      hash = "sha256-lIAOZp0JOd6ZqCU2Irzbp38ZIb6L3b5XrfiOalUeQOI=";
    };

    nativeBuildInputs = [
      qmk
      gcc-arm-embedded
    ];

    postPatch = ''
      mkdir -p keyboards/${keyboard}/keymaps/${keymap}
      cp ${./keymap.c} keyboards/${keyboard}/keymaps/${keymap}/keymap.c
      cp ${./rules.mk} keyboards/${keyboard}/keymaps/${keymap}/rules.mk
      patchShebangs util
    '';

    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR QMK_HOME=$PWD
      make ${keyboard}:${keymap} SKIP_GIT=yes SKIP_VERSION=yes -j$NIX_BUILD_CORES
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm644 -t $out *.bin
      runHook postInstall
    '';
  };
in
writeShellApplication {
  name = "k2he-flash";
  runtimeInputs = [ dfu-util ];
  passthru = { inherit firmware; };
  text = ''
    bin="$(echo ${firmware}/*.bin)"
    echo "Firmware: $bin"
    echo "Waiting for the K2 HE in DFU mode (hold Esc while plugging it in)..."
    until dfu-util -l 2>/dev/null | grep -q '0483:df11'; do sleep 1; done
    # Same command as `qmk flash` for stm32-dfu boards.
    dfu-util -a 0 -d 0483:df11 -s 0x08000000:leave -D "$bin"
  '';
}

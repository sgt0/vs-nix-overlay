{
  lib,
  stdenv,
  fetchurl,
  unzip,
}: let
  assets = {
    x86_64-linux = {
      suffix = "x86_64-linux-gnu";
      hash = "sha256-vqdkQfcJ1M1Wt/Jn1Wlz3d0RL2uaXii7sBiSN1WEpls=";
    };
    aarch64-linux = {
      suffix = "aarch64-linux-gnu";
      hash = "sha256-LEGFQD6XIqyhs89978hHxgT3EoJ5bK9hXDmzwaDR7+4=";
    };
    x86_64-darwin = {
      suffix = "x86_64-macos";
      hash = "sha256-qfk+TfSVhHRs8EMdlSVPieupm6GqVWubNulK9uI60To=";
    };
    aarch64-darwin = {
      suffix = "aarch64-macos";
      hash = "sha256-M2X4RK0187BOEDBcWe/jESMHl205nl9UTwjZFZpyPXI=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system}
    or (throw "zscene: unsupported system ${stdenv.hostPlatform.system}");
in
  stdenv.mkDerivation rec {
    pname = "zscene";
    # renovate: datasource=github-releases depName=adworacz/zscene
    version = "0.6";

    src = fetchurl {
      url = "https://github.com/adworacz/zscene/releases/download/${version}/zscene-${asset.suffix}.zip";
      inherit (asset) hash;
    };

    nativeBuildInputs = [
      unzip
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      install -Dm644 libzscene${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/libzscene${stdenv.hostPlatform.extensions.sharedLibrary}
      mkdir -p $out/lib/vapoursynth
      ln -s $out/lib/libzscene${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/vapoursynth/libzscene${stdenv.hostPlatform.extensions.sharedLibrary}

      runHook postInstall
    '';

    meta = with lib; {
      description = "Scene change detection for Vapoursynth";
      homepage = "https://github.com/adworacz/zscene";
      license = licenses.mit;
      sourceProvenance = [sourceTypes.binaryNativeCode];
      platforms = attrNames assets;
    };
  }

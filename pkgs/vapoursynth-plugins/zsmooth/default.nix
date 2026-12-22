{
  lib,
  stdenv,
  fetchurl,
  unzip,
}: let
  assets = {
    x86_64-linux = {
      suffix = "x86_64-linux-gnu";
      hash = "sha256-DBYgRXHiUKB3ZjQtgnhtXVMvdLS6ob/vmjCs4xFM/f8=";
    };
    aarch64-linux = {
      suffix = "aarch64-linux-gnu";
      hash = "sha256-/IorZ2/BwX8bF7pnMUU2ka5wnSqwacoaxkO2pMM9vVA=";
    };
    x86_64-darwin = {
      suffix = "x86_64-macos";
      hash = "sha256-zrTKsGS6NuQQcvuoJw0bg40V2c7zb1MnPMmmymjvr/M=";
    };
    aarch64-darwin = {
      suffix = "aarch64-macos";
      hash = "sha256-Dd8e4VteMptOgaIycN/rDLvofzMKyetPfMZH/iSrlF0=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system}
    or (throw "zsmooth: unsupported system ${stdenv.hostPlatform.system}");
in
  stdenv.mkDerivation rec {
    pname = "zsmooth";
    # renovate: datasource=github-releases depName=adworacz/zsmooth
    version = "0.20.1";

    src = fetchurl {
      url = "https://github.com/adworacz/zsmooth/releases/download/${version}/zsmooth-${asset.suffix}.zip";
      inherit (asset) hash;
    };

    nativeBuildInputs = [
      unzip
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      install -Dm644 libzsmooth${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/libzsmooth${stdenv.hostPlatform.extensions.sharedLibrary}
      mkdir -p $out/lib/vapoursynth
      ln -s $out/lib/libzsmooth${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/vapoursynth/libzsmooth${stdenv.hostPlatform.extensions.sharedLibrary}

      runHook postInstall
    '';

    meta = with lib; {
      description = "Cross-platform smoothing functions written in Zig";
      homepage = "https://github.com/adworacz/zsmooth";
      license = licenses.mit;
      sourceProvenance = [sourceTypes.binaryNativeCode];
      platforms = attrNames assets;
    };
  }

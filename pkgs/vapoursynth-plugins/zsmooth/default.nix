{
  lib,
  stdenv,
  fetchurl,
  unzip,
}: let
  assets = {
    x86_64-linux = {
      suffix = "x86_64-linux-gnu";
      hash = "sha256-lzXJiX29lHVeehZTI/5jkLd006aIXJLB/quVe406PfU=";
    };
    aarch64-linux = {
      suffix = "aarch64-linux-gnu";
      hash = "sha256-JCgsLsR/x2B/Vx9ji96MasvLkNgrbTLOOLhmIGA9vNk=";
    };
    x86_64-darwin = {
      suffix = "x86_64-macos";
      hash = "sha256-eSC4lFR7O86+VVmluoXlNGTW4SOgVV5IfUliYxMJIxI=";
    };
    aarch64-darwin = {
      suffix = "aarch64-macos";
      hash = "sha256-HQQIcsBB2c7bfkikgRJjUA/fGoL8ltZiTX51qlfIqOI=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system}
    or (throw "zsmooth: unsupported system ${stdenv.hostPlatform.system}");
in
  stdenv.mkDerivation rec {
    pname = "zsmooth";
    # renovate: datasource=github-releases depName=adworacz/zsmooth
    version = "0.20.2";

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

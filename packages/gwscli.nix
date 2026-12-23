{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  # 配布元にバージョン付き URL がないため，更新されるとハッシュが変わる．
  # ci/update-packages/gwscli.sh が毎日取り直して PR を作る．
  sources = {
    aarch64-darwin = {
      platform = "macos_silicon";
      hash = "sha256-opM0HOKm5L3n3eA6uff5TkoZgbdXjpASOGTqniLOcRc=";
    };
    x86_64-linux = {
      platform = "linux";
      hash = "sha256-DfUjBIlJinOYP94/FnEGjoAb7iHvk/xk3G4YbJAvAVA=";
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "gwscli: unsupported system ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "gwscli";
  version = "1.0.24";

  src = fetchurl {
    url = "https://dl.google.com/workspace-cli/${source.platform}/gwscli";
    inherit (source) hash;
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/gwscli
    runHook postInstall
  '';

  meta = {
    description = "Official Google Workspace CLI";
    homepage = "https://developers.google.com/workspace/guides/workspace-cli";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "gwscli";
  };
}

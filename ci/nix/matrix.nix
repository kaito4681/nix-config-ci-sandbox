{ flake }:

let
  runners = {
    x86_64-linux = "ubuntu-24.04";
    aarch64-linux = "ubuntu-24.04-arm";
    aarch64-darwin = "macos-latest";
    # Intel 向けの標準ランナーには latest ラベルがない。
    x86_64-darwin = "macos-26-intel";
  };
  # 再実行のときに使うランナー。macOS arm64 は混んでいてランナーが割り当てられず
  # 打ち切られることがあるので，別のイメージ (別のプール) に切り替える。
  fallbackRunners = runners // {
    aarch64-darwin = "macos-15";
  };
  entries =
    kind: configurations: suffix:
    map (
      name:
      let
        system =
          (
            if kind == "home" then
              configurations.${name}.activationPackage
            else
              configurations.${name}.config.system.build.toplevel
          ).system;
      in
      {
        inherit kind name system;
        runner = runners.${system};
        fallback-runner = fallbackRunners.${system};
        target = "${
          if kind == "home" then "homeConfigurations" else "nixosConfigurations"
        }.${name}.${suffix}";
      }
    ) (builtins.attrNames configurations);
in
{
  include =
    entries "home" flake.homeConfigurations "activationPackage"
    ++ entries "nixos" flake.nixosConfigurations "config.system.build.toplevel";
}

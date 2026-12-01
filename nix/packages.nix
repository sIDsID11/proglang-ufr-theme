pkgs:
let
  root = ../.;
  manifest = builtins.fromJSON (builtins.readFile ../vscode/package.json);
in
{
  neovim = pkgs.vimUtils.buildVimPlugin {
    pname = "proglang-ufr-theme";
    version = "0-unstable";
    src = pkgs.lib.fileset.toSource {
      inherit root;
      fileset = pkgs.lib.fileset.unions [
        ../colors
        ../doc
        ../img
        ../lua
        ../LICENSE
      ];
    };
  };

  vscode = pkgs.vscode-utils.buildVscodeExtension {
    pname = manifest.name;
    inherit (manifest) version;
    vscodeExtPublisher = manifest.publisher;
    vscodeExtName = manifest.name;
    vscodeExtUniqueId = "${manifest.publisher}.${manifest.name}";
    src = ../vscode;
    sourceRoot = "vscode";
  };

  gnome = pkgs.runCommand "proglang-ufr-gnome-themes" { } ''
    mkdir -p "$out/share/themes" "$out/share/proglang-ufr-theme"
    cp -R ${../gnome/gtk3}/. "$out/share/themes"
    cp -R ${../gnome/gtk4} "$out/share/proglang-ufr-theme/gtk4"
    cp -R ${../gnome/shell} "$out/share/proglang-ufr-theme/shell"
    install -Dm644 ${../LICENSE} "$out/share/licenses/proglang-ufr-theme/LICENSE"
  '';
}

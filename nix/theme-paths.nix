let
  variants = [
    "unidark"
    "unilight"
    "univerydark"
    "univerylight"
  ];
  themeFiles = dir: extension: builtins.listToAttrs (
    map (variant: {
      name = variant;
      value = dir + "/${variant}.${extension}";
    }) variants
  );
in
{
  ghostty = themeFiles ../terminals/ghostty "conf";
  kitty = themeFiles ../terminals/kitty "conf";
  neovim = themeFiles ../colors "lua";
  opencode = themeFiles ../opencode/themes "json";
  zsh = ../terminals/oh-my-zsh/proglang.zsh-theme;
  gnome = {
    gtk3 = builtins.listToAttrs (
      map (variant: {
        name = variant;
        value = ../gnome/gtk3 + "/proglang-ufr-${variant}";
      }) variants
    );
    gtk4 = themeFiles ../gnome/gtk4 "css";
    shell = themeFiles ../gnome/shell "css";
    shellExtension = {
      metadata = ../gnome/shell/metadata.json;
      entrypoint = ../gnome/shell/extension.js;
    };
  };
}

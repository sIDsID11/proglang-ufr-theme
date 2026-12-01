# GNOME themes

The four variants share the palette in
[`lua/proglang_colors/init.lua`](../lua/proglang_colors/init.lua). GTK 3 uses
Adwaita's bundled stylesheet for each variant and layers color rules over it.
GTK 4 uses semantic libadwaita color variables and a few stock GTK color rules.
GNOME Shell keeps its built-in theme and loads a color stylesheet on top.

## Compatibility and switching

| Layer | Target versions | Dark Style behavior |
| --- | --- | --- |
| GTK 4 | GTK 4.20+, libadwaita 1.8+ | The two selected palettes switch through GTK CSS media queries. |
| GTK 3 | GTK 3.24 | Choose a named theme manually. GTK 3 has no system color-scheme media query. |
| GNOME Shell | GNOME Shell 49 and 50 | The included extension switches palettes on the Shell's color-scheme notification. |

GTK 4 and Shell read the native preference
`org.gnome.desktop.interface color-scheme`. **Dark Style** selects the dark
slot when enabled and the light slot when disabled. You can also read that
preference with `gsettings get org.gnome.desktop.interface color-scheme`.
GTK 4 and Shell suspend their palette overrides when their toolkit reports
High Contrast.

App authors control libadwaita styling. User CSS can interact with app-specific
styles, app-forced light or dark modes, and future widget changes. An app's
forced mode can differ from the system-driven palette. Stock GTK 4 widgets
with literal colors and GTK 3 widgets with embedded Adwaita colors may retain
some native tints. Use a single Shell theme extension at a time to avoid
overlapping rules. The included extension is needed because GNOME Shell's
native stylesheet variant can use dark for both `default` and `prefer-dark`.
User Themes is optional for other themes and plays no role in this setup.
The login screen and third-party docks are outside the scope of the overlay.
[GTK color-scheme media query](https://docs.gtk.org/gtk4/property.CssProvider.prefers-color-scheme.html),
[libadwaita appearance](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/1-latest/styles-and-appearance.html),
[GNOME Shell variant selection](https://github.com/GNOME/gnome-shell/blob/50.0/js/ui/main.js#L415-L431).

Flatpak apps can follow Dark Style through the settings portal. Each app reads
its own sandboxed GTK configuration. The host GTK 4 CSS and the local named
GTK 3 themes may be unavailable there. If you choose to use GTK 4 overrides in
a Flatpak app, copy the same CSS files under
`~/.var/app/APP_ID/config/gtk-4.0/`, preserve existing app CSS, and check the
app's runtime GTK version first.

## Home Manager

Import `proglang-theme.homeManagerModules.gnome` or
`proglang-theme.homeManagerModules.default`. Each layer is independently
opt-in.

```nix
{
  imports = [ proglang-theme.homeManagerModules.gnome ];

  proglang-ufr-theme.gnome = {
    enable = true;
    light = "unilight";     # or univerylight
    dark = "univerydark";   # or unidark
    gtk3.enable = true;
    gtk4.enable = true;
    shell.enable = false;
    icons.enable = false;
  };
}
```

Run `home-manager switch` as usual. The module installs all four GTK 3
themes. Choose one in GNOME Tweaks under **Appearance → Legacy Applications**
or use the GTK 3 activation command below. If you already manage the GTK 3
theme name declaratively, select the desired `proglang-ufr-<variant>` there.

GTK 4 installs two separate palette files. When Home Manager's GTK 4
configuration is enabled, the module prepends the imports to
`gtk.gtk4.extraCss`, preserving your existing CSS. Otherwise, Home Manager
creates the entry-point `gtk.css` and applies its usual file-collision checks.
If you maintain that file yourself, set `gtk4.manageCss = false` and add the
two imports from the GTK 4 section below. Check for a collision or set
`manageCss = false` before switching with a Home Manager backup suffix.

Set `shell.enable = true` to install the Shell extension and selected
palettes. Enable the extension separately with the command under GNOME Shell
below. The module leaves the extension list and desktop preference under your
control.

Set `icons.enable = true` to install and select the Freiburg folder icon
theme. If you already set an icon theme in Home Manager, that setting
takes precedence. Reopen Files after switching.

To remove, first restore your GTK 3 theme and disable the Shell extension if
active. Remove any GTK 4 imports you added manually. Disable the relevant
module options and run `home-manager switch` again, then restart apps.

Without Home Manager, `nix build path:.#gnome` creates a package with named
GTK 3 themes in `result/share/themes/` and GTK 4 and Shell files in
`result/share/proglang-ufr-theme/`. The icon theme is in
`result/share/icons/Proglang-UFR/`. Use those paths in place of the checkout
paths below if installing from the package. The flake also exposes
`themePaths.gnome.gtk3`, `themePaths.gnome.gtk4`, `themePaths.gnome.shell`, and
`themePaths.gnome.shellExtension` for direct use.

## Manual installation

Run commands from the repository root. Choose a light and dark variant before
installing GTK 4 or Shell. Run only the sections you want.

```sh
gnome_root="$PWD/gnome"
gnome_config="${XDG_CONFIG_HOME:-$HOME/.config}"
gnome_data="${XDG_DATA_HOME:-$HOME/.local/share}"
gnome_light=unilight
gnome_dark=univerydark
```

### GTK 4

Install the color files. The links use unique names and fail if either target
is already occupied. Keep the checkout or package path available as long as
you use the links.

```sh
(
  set -eu
  mkdir -p "$gnome_config/gtk-4.0"
  ln -sT "$gnome_root/gtk4/$gnome_light.css" "$gnome_config/gtk-4.0/proglang-ufr-light.css"
  ln -sT "$gnome_root/gtk4/$gnome_dark.css" "$gnome_config/gtk-4.0/proglang-ufr-dark.css"
)
```

Add the imports at the top of your existing `$gnome_config/gtk-4.0/gtk.css`,
or create that file with these two lines if it is absent. Restart GTK 4 apps
after installing. Subsequent Dark Style changes apply while supported apps
are running.

```css
@import url("proglang-ufr-light.css");
@import url("proglang-ufr-dark.css");
```

For removal, delete the two imports, then remove the two palette links you
installed. If you created `gtk.css` for this theme and it is now empty, you can
remove it too. Restart apps to restore their normal styling.

### GTK 3

Install the four named themes with the following commands. For the Nix
package, use `gtk3_root="$PWD/result/share/themes"` instead.

```sh
gtk3_root="$gnome_root/gtk3"
(
  set -eu
  mkdir -p "$gnome_data/themes"
  for theme in "$gtk3_root"/proglang-ufr-uni*; do
    ln -sT "$theme" "$gnome_data/themes/${theme##*/}"
  done
)
```

Record your current theme, then select a variant in GNOME Tweaks or use
`gsettings`. Repeat the second command with a different name to change
variants.

```sh
gsettings get org.gnome.desktop.interface gtk-theme
gsettings set org.gnome.desktop.interface gtk-theme 'proglang-ufr-unilight'
```

Before removing the four theme links under `$gnome_data/themes/`, restore
your saved theme name with `gsettings set` or restore your distribution's
default with `gsettings reset org.gnome.desktop.interface gtk-theme`.
This setting is separate from Dark Style.

### GNOME Shell

```sh
gnome_uuid=proglang-ufr-theme@proglang.github.io
gnome_extension="$gnome_data/gnome-shell/extensions/$gnome_uuid"
(
  set -eu
  mkdir -p "$gnome_data/gnome-shell/extensions"
  mkdir "$gnome_extension"
  cp "$gnome_root/shell/metadata.json" "$gnome_root/shell/extension.js" "$gnome_extension/"
  cp "$gnome_root/shell/$gnome_light.css" "$gnome_extension/palette-light.css"
  cp "$gnome_root/shell/$gnome_dark.css" "$gnome_extension/palette-dark.css"
)
```

Log out and back in so Shell discovers the extension, then run
`gnome-extensions enable proglang-ufr-theme@proglang.github.io` or enable it
in the Extensions app. If the extension directory already exists, the
installation commands stop before copying any files. To change the variants,
disable the extension, replace its two palette files with the desired CSS,
and enable it again.

To restore the stock Shell, run
`gnome-extensions disable proglang-ufr-theme@proglang.github.io`. Remove the
four files you installed from the extension directory, then remove the empty
directory.

### Folder icons

The icon theme uses the GNOME Project’s Adwaita artwork for regular and
special folders such as Home, Desktop, and Downloads. The build replaces the
blue fills and gradient stops with Freiburg palette colors in both appearances.
The theme inherits the other Adwaita icons, including symbolic sidebar icons.
Upstream artwork licenses are included in the package.

```sh
nix build path:.#gnome
mkdir -p "$gnome_data/icons"
ln -sT "$PWD/result/share/icons/Proglang-UFR" "$gnome_data/icons/Proglang-UFR"
gsettings get org.gnome.desktop.interface icon-theme
gsettings set org.gnome.desktop.interface icon-theme 'Proglang-UFR'
```

Save the previous icon theme name before switching. To remove the theme,
restore that name and remove the `Proglang-UFR` link. With Home Manager,
set `icons.enable = false` and rebuild.

## Regeneration and checks

From the repository root, edit the canonical Lua palette and run
`scripts/generate-gnome.sh` with Neovim on your path. `sh scripts/test.sh`
regenerates into a temporary directory, compares the results with the
checked-in files, and checks palette membership and foreground contrast.
The Linux Nix check loads the stylesheets with GTK 3, GTK 4, and Shell's St
parser. The Nix workflow also builds the theme package and evaluates the Home
Manager modules.

A visual pass requires a GNOME desktop session. With a GTK 4 app open, toggle
Dark Style in Quick Settings and check the app and Shell in both modes.
Inspect panel menus, calendar, notifications, Quick Settings, overview
search, and the dash. Check a GTK 3 app with each named theme. Finally,
disable the layers and verify that the previous appearance returns.

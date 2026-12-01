import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

export default class ProgLangTheme extends Extension {
    enable() {
        this._context = St.ThemeContext.get_for_stage(global.stage);
        this._settings = St.Settings.get();
        this._settings.connectObject(
            'notify::color-scheme', () => this._sync(),
            'notify::high-contrast', () => this._sync(), this);
        this._sync();
    }

    disable() {
        this._settings?.disconnectObject(this);
        this._unload();
        this._settings = null;
        this._context = null;
    }

    _unload() {
        if (this._stylesheet) {
            // Shell carries custom stylesheets over when it rebuilds the theme.
            this._context.get_theme().unload_stylesheet(this._stylesheet);
            this._stylesheet = null;
        }
    }

    _sync() {
        const dark = this._settings.color_scheme === St.SystemColorScheme.PREFER_DARK;
        const stylesheet = this.dir.get_child(dark ? 'palette-dark.css' : 'palette-light.css');
        if (this._settings.high_contrast) {
            this._unload();
        } else if (!this._stylesheet?.equal(stylesheet)) {
            const theme = this._context.get_theme();
            theme.load_stylesheet(stylesheet);
            this._unload();
            this._stylesheet = stylesheet;
        }
    }
}

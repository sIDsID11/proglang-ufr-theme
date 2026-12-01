"""Load every generated stylesheet with the corresponding GNOME CSS parser."""

import ctypes as c
from pathlib import Path
import sys

kind, library = sys.argv[1:]
css = c.CDLL(library)
pointer = c.c_void_p


def bind(library, name, result, *args):
    function = getattr(library, name)
    function.restype = result
    function.argtypes = args
    return function


if kind == "shell":
    theme = bind(css, "st_theme_new", pointer, pointer, pointer, pointer)(None, None, None)
    file_for_path = bind(css, "g_file_new_for_path", pointer, c.c_char_p)
    load = bind(css, "st_theme_load_stylesheet", c.c_int, pointer, pointer, pointer)
    unload = bind(css, "st_theme_unload_stylesheet", None, pointer, pointer)
    for path in sorted(Path("gnome/shell").glob("uni*.css")):
        file = file_for_path(bytes(path))
        assert load(theme, file, None), f"St could not load {path}"
        unload(theme, file)
else:
    new = bind(css, "gtk_css_provider_new", pointer)
    if kind == "gtk3":
        assert bind(css, "gtk_init_check", c.c_int, pointer, pointer)(None, None), "GTK 3 requires a test display"
        paths = Path("gnome/gtk3").glob("*/gtk-3.0/gtk.css")
        load = bind(css, "gtk_css_provider_load_from_path", c.c_int, pointer, c.c_char_p, pointer)
    else:
        paths = Path("gnome/gtk4").glob("*.css")
        load = bind(css, "gtk_css_provider_load_from_path", None, pointer, c.c_char_p)
    connect = bind(css, "g_signal_connect_data", c.c_ulong, pointer, c.c_char_p,
                   pointer, pointer, pointer, c.c_int)
    unref = bind(css, "g_object_unref", None, pointer)

    class Error(c.Structure):
        _fields_ = [("domain", c.c_uint), ("code", c.c_int), ("message", c.c_char_p)]

    errors = []

    @c.CFUNCTYPE(None, pointer, pointer, c.POINTER(Error), pointer)
    def parsing_error(_provider, _section, error, _data):
        errors.append(error.contents.message.decode())

    for path in sorted(paths):
        provider = new()
        connect(provider, b"parsing-error", parsing_error, None, None, 0)
        if kind == "gtk3":
            assert load(provider, bytes(path), None), f"GTK 3 could not load {path}"
        else:
            load(provider, bytes(path))
        assert not errors, f"{path}: {errors}"
        unref(provider)

print(f"{kind}: generated CSS parsed")

#!/usr/bin/env python3
# Color Picker für Niri/Wayland:
# Durchsichtiges Overlay (Bildschirm bleibt unverändert), Lupe + Farbvorschau
# am Cursor. Linksklick kopiert den Hex-Wert, Esc/Rechtsklick bricht ab.

import os
import subprocess
import sys
import tempfile

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GdkPixbuf, Gtk, GtkLayerShell  # noqa: E402
import cairo  # noqa: E402

ZOOM_PIXELS = 11      # Pixel pro Seite in der Lupe (ungerade)
ZOOM_FACTOR = 10      # Vergrößerung
OFFSET = 24           # Abstand Vorschau <-> Cursor
SWATCH_H = 34
BG = (0x0A / 255, 0x04 / 255, 0x10 / 255)
FG = (0xDE / 255, 0xDB / 255, 0xE2 / 255)


def grab(geo):
    fd, path = tempfile.mkstemp(suffix=".png", dir=os.environ.get("XDG_RUNTIME_DIR"))
    os.close(fd)
    try:
        region = f"{geo.x},{geo.y} {geo.width}x{geo.height}"
        subprocess.run(["grim", "-g", region, "-t", "png", path], check=True)
        return GdkPixbuf.Pixbuf.new_from_file(path)
    finally:
        os.unlink(path)


class Picker(Gtk.Window):
    def __init__(self, app, monitor):
        super().__init__()
        self.app = app
        geo = monitor.get_geometry()
        self.shot = grab(geo)
        self.scale = self.shot.get_width() / geo.width
        self.pos = None

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_monitor(self, monitor)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_exclusive_zone(self, -1)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.EXCLUSIVE)
        for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                     GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
            GtkLayerShell.set_anchor(self, edge, True)

        visual = self.get_screen().get_rgba_visual()
        if visual:
            self.set_visual(visual)
        self.set_app_paintable(True)

        self.add_events(Gdk.EventMask.POINTER_MOTION_MASK
                        | Gdk.EventMask.BUTTON_PRESS_MASK
                        | Gdk.EventMask.LEAVE_NOTIFY_MASK)
        self.connect("draw", self.on_draw)
        self.connect("motion-notify-event", self.on_motion)
        self.connect("leave-notify-event", self.on_leave)
        self.connect("button-press-event", self.on_button)
        self.connect("key-press-event", self.on_key)
        self.connect("realize", self.on_realize)

    def on_realize(self, _w):
        cursor = Gdk.Cursor.new_from_name(self.get_display(), "crosshair")
        self.get_window().set_cursor(cursor)

    def pixel(self, px, py):
        px = min(max(px, 0), self.shot.get_width() - 1)
        py = min(max(py, 0), self.shot.get_height() - 1)
        n = self.shot.get_n_channels()
        off = py * self.shot.get_rowstride() + px * n
        data = self.shot.get_pixels()
        return data[off], data[off + 1], data[off + 2]

    def current(self):
        x, y = self.pos
        return int(x * self.scale), int(y * self.scale)

    def on_motion(self, _w, ev):
        self.pos = (ev.x, ev.y)
        self.queue_draw()

    def on_leave(self, _w, _ev):
        self.pos = None
        self.queue_draw()

    def on_button(self, _w, ev):
        if ev.button == 1:
            self.pos = (ev.x, ev.y)
            r, g, b = self.pixel(*self.current())
            self.app.finish(f"#{r:02x}{g:02x}{b:02x}")
        else:
            self.app.finish(None)
        return True

    def on_key(self, _w, ev):
        if ev.keyval == Gdk.KEY_Escape:
            self.app.finish(None)
        return True

    def on_draw(self, _w, cr):
        cr.set_operator(cairo.OPERATOR_SOURCE)
        cr.set_source_rgba(0, 0, 0, 0)
        cr.paint()
        cr.set_operator(cairo.OPERATOR_OVER)
        if self.pos is None:
            return False

        cx, cy = self.current()
        r, g, b = self.pixel(cx, cy)
        hexval = f"#{r:02x}{g:02x}{b:02x}"

        size = ZOOM_PIXELS * ZOOM_FACTOR
        w, h = size, size + SWATCH_H
        aw, ah = self.get_allocated_width(), self.get_allocated_height()
        x0 = self.pos[0] + OFFSET
        y0 = self.pos[1] + OFFSET
        if x0 + w > aw:
            x0 = self.pos[0] - OFFSET - w
        if y0 + h > ah:
            y0 = self.pos[1] - OFFSET - h

        # Rahmen
        cr.set_source_rgb(*BG)
        cr.rectangle(x0 - 3, y0 - 3, w + 6, h + 6)
        cr.fill()

        # Lupe (nächster Nachbar, kein Weichzeichnen)
        half = ZOOM_PIXELS // 2
        for j in range(ZOOM_PIXELS):
            for i in range(ZOOM_PIXELS):
                pr, pg, pb = self.pixel(cx - half + i, cy - half + j)
                cr.set_source_rgb(pr / 255, pg / 255, pb / 255)
                cr.rectangle(x0 + i * ZOOM_FACTOR, y0 + j * ZOOM_FACTOR,
                             ZOOM_FACTOR, ZOOM_FACTOR)
                cr.fill()

        # Markierung des gewählten Pixels
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        mark = (0, 0, 0) if lum > 140 else (1, 1, 1)
        cr.set_source_rgb(*mark)
        cr.set_line_width(1.5)
        cr.rectangle(x0 + half * ZOOM_FACTOR + 0.75, y0 + half * ZOOM_FACTOR + 0.75,
                     ZOOM_FACTOR - 1.5, ZOOM_FACTOR - 1.5)
        cr.stroke()

        # Farbfeld + Hex
        sy = y0 + size + 3
        sw = SWATCH_H - 3
        cr.set_source_rgb(r / 255, g / 255, b / 255)
        cr.rectangle(x0, sy, sw, sw)
        cr.fill()
        cr.set_source_rgb(*FG)
        cr.select_font_face("FantasqueSansM Nerd Font Mono",
                            cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
        cr.set_font_size(16)
        ext = cr.text_extents(hexval)
        cr.move_to(x0 + sw + 8, sy + sw / 2 - ext.y_bearing - ext.height / 2)
        cr.show_text(hexval)
        return False


class App:
    def __init__(self):
        self.result = None
        display = Gdk.Display.get_default()
        self.windows = [Picker(self, display.get_monitor(i))
                        for i in range(display.get_n_monitors())]
        for w in self.windows:
            w.show_all()

    def finish(self, color):
        self.result = color
        for w in self.windows:
            w.hide()
        Gtk.main_quit()


def main():
    app = App()
    Gtk.main()
    if not app.result:
        return 0
    subprocess.run(["wl-copy"], input=app.result.encode(), check=True)
    subprocess.run(["notify-send", "-a", "Color Picker", "Farbe kopiert", app.result])
    return 0


if __name__ == "__main__":
    sys.exit(main())

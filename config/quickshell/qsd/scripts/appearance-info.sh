#!/bin/sh
gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null | tr -d "'"
gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null | tr -d "'"
gsettings get org.gnome.desktop.interface font-name 2>/dev/null | tr -d "'"
gsettings get org.gnome.desktop.interface monospace-font-name 2>/dev/null | tr -d "'"
gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'"
gsettings get org.gnome.desktop.interface cursor-theme 2>/dev/null | tr -d "'"

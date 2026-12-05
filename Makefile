PREFIX ?= /usr/local
DESTDIR ?=
THEMEDIR ?= $(PREFIX)/share/themes
DATADIR ?= $(PREFIX)/share/modus-gtk-theme

ADW_GTK3_DIR ?= /usr/share/themes
BUILD_DIR ?= build
SRC_DIR := src

SASS ?= sass
INSTALL ?= install
SED ?= sed

SASS_FILES := $(wildcard $(SRC_DIR)/sass/*.scss \
	$(SRC_DIR)/sass/gtk-3.0/*.scss \
	$(SRC_DIR)/sass/gtk-4.0/*.scss)

GTK3_LIGHT := $(BUILD_DIR)/gtk-3.0/gtk.css
GTK3_DARK := $(BUILD_DIR)/gtk-3.0/gtk-dark.css
GTK4_OVERLAY_LIGHT := $(BUILD_DIR)/gtk-4.0/overlay-gtk.css
GTK4_OVERLAY_DARK := $(BUILD_DIR)/gtk-4.0/overlay-gtk-dark.css
GTK4_THEME_LIGHT := $(BUILD_DIR)/gtk-4.0/theme-gtk.css
GTK4_THEME_DARK := $(BUILD_DIR)/gtk-4.0/theme-gtk-dark.css
OPERANDI_INDEX := $(BUILD_DIR)/Modus-Operandi/index.theme
VIVENDI_INDEX := $(BUILD_DIR)/Modus-Vivendi/index.theme

.PHONY: all clean install uninstall

all: $(GTK3_LIGHT) $(GTK3_DARK) \
	$(GTK4_OVERLAY_LIGHT) $(GTK4_OVERLAY_DARK) \
	$(GTK4_THEME_LIGHT) $(GTK4_THEME_DARK) \
	$(OPERANDI_INDEX) $(VIVENDI_INDEX)

$(GTK3_LIGHT): $(SRC_DIR)/gtk-3.0/gtk.scss $(SASS_FILES)
	@base="$(ADW_GTK3_DIR)/adw-gtk3/gtk-3.0/gtk.css"; \
	if [ ! -f "$$base" ]; then \
		echo "Missing adw-gtk3 light stylesheet: $$base" >&2; \
		echo "Set ADW_GTK3_DIR to the themes dir containing adw-gtk3" >&2; \
		exit 1; \
	fi; \
	mkdir -p "$(dir $@)"; \
	$(SASS) --no-source-map "$<" "$@.overlay"; \
	cat "$$base" "$@.overlay" > "$@"; \
	rm -f "$@.overlay"
	test -s "$@"

$(GTK3_DARK): $(SRC_DIR)/gtk-3.0/gtk-dark.scss $(SASS_FILES)
	@base="$(ADW_GTK3_DIR)/adw-gtk3-dark/gtk-3.0/gtk.css"; \
	if [ ! -f "$$base" ]; then \
		echo "Missing adw-gtk3-dark stylesheet: $$base" >&2; \
		echo "Set ADW_GTK3_DIR to the themes dir containing adw-gtk3" >&2; \
		exit 1; \
	fi; \
	mkdir -p "$(dir $@)"; \
	$(SASS) --no-source-map "$<" "$@.overlay"; \
	cat "$$base" "$@.overlay" > "$@"; \
	rm -f "$@.overlay"
	test -s "$@"

$(GTK4_OVERLAY_LIGHT): $(SRC_DIR)/gtk-4.0/gtk.scss $(SASS_FILES)
	mkdir -p "$(dir $@)"
	$(SASS) --no-source-map "$<" "$@"
	test -s "$@"

$(GTK4_OVERLAY_DARK): $(SRC_DIR)/gtk-4.0/gtk-dark.scss $(SASS_FILES)
	mkdir -p "$(dir $@)"
	$(SASS) --no-source-map "$<" "$@"
	test -s "$@"

$(GTK4_THEME_LIGHT): $(SRC_DIR)/gtk-4.0/theme.scss $(SASS_FILES)
	mkdir -p "$(dir $@)"
	$(SASS) --no-source-map "$<" "$@"
	test -s "$@"

$(GTK4_THEME_DARK): $(SRC_DIR)/gtk-4.0/theme-dark.scss $(SASS_FILES)
	mkdir -p "$(dir $@)"
	$(SASS) --no-source-map "$<" "$@"
	test -s "$@"

$(OPERANDI_INDEX): $(SRC_DIR)/index.theme.in
	mkdir -p "$(dir $@)"
	$(SED) \
		-e 's/@THEME_NAME@/Modus-Operandi/g' \
		-e 's/@THEME_COMMENT@/Modus Themes Standard light GTK theme/g' \
		"$<" > "$@"

$(VIVENDI_INDEX): $(SRC_DIR)/index.theme.in
	mkdir -p "$(dir $@)"
	$(SED) \
		-e 's/@THEME_NAME@/Modus-Vivendi/g' \
		-e 's/@THEME_COMMENT@/Modus Themes Standard dark GTK theme/g' \
		"$<" > "$@"

install: all
	$(INSTALL) -Dm644 "$(GTK4_OVERLAY_LIGHT)" \
		"$(DESTDIR)$(DATADIR)/gtk-4.0/gtk.css"
	$(INSTALL) -Dm644 "$(GTK4_OVERLAY_DARK)" \
		"$(DESTDIR)$(DATADIR)/gtk-4.0/gtk-dark.css"
	$(INSTALL) -Dm644 "$(OPERANDI_INDEX)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/index.theme"
	$(INSTALL) -Dm644 "$(GTK3_LIGHT)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-3.0/gtk.css"
	$(INSTALL) -Dm644 "$(GTK3_DARK)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-3.0/gtk-dark.css"
	$(INSTALL) -Dm644 "$(GTK4_THEME_LIGHT)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-4.0/gtk.css"
	$(INSTALL) -Dm644 "$(GTK4_THEME_DARK)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-4.0/gtk-dark.css"
	mkdir -p "$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-3.0/assets"
	cp -r "$(ADW_GTK3_DIR)/adw-gtk3/gtk-3.0/assets/." \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi/gtk-3.0/assets/"
	$(INSTALL) -Dm644 "$(VIVENDI_INDEX)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Vivendi/index.theme"
	$(INSTALL) -Dm644 "$(GTK3_DARK)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Vivendi/gtk-3.0/gtk.css"
	$(INSTALL) -Dm644 "$(GTK4_THEME_DARK)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Vivendi/gtk-4.0/gtk.css"
	mkdir -p "$(DESTDIR)$(THEMEDIR)/Modus-Vivendi/gtk-3.0/assets"
	cp -r "$(ADW_GTK3_DIR)/adw-gtk3-dark/gtk-3.0/assets/." \
		"$(DESTDIR)$(THEMEDIR)/Modus-Vivendi/gtk-3.0/assets/"

uninstall:
	rm -rf "$(DESTDIR)$(DATADIR)" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Operandi" \
		"$(DESTDIR)$(THEMEDIR)/Modus-Vivendi"

clean:
	rm -rf "$(BUILD_DIR)"

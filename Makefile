ASY_INPUTS := $(wildcard figures/*.asy)
SVG_OUTPUTS := $(ASY_INPUTS:.asy=.svg)
TYP_INPUTS := $(wildcard recitations/*.typ extras/*.typ *.typ)
PDF_OUTPUTS := $(TYP_INPUTS:.typ=.pdf)

.PHONY: all figs posters html html-watch install-evan

all: $(SVG_OUTPUTS) $(PDF_OUTPUTS) posters html

figs: $(SVG_OUTPUTS)

figures/%.svg: figures/%.asy
	cd figures; asy -f svg $(notdir $<) -o $(basename $(notdir $@))

posters: published/poster-ints.pdf published/poster-stokes.pdf

published/poster-ints.pdf: figures/integrals-triangle.asy
	cd figures; asy -f pdf $(notdir $<) -o ../published/poster-ints
published/poster-stokes.pdf: figures/integrals-stokes.asy figures/stokes_base.asy
	cd figures; asy -f pdf $(notdir $<) -o ../published/poster-stokes

%.pdf: %.typ
	typst compile $<

lamv.pdf: lamv.typ $(wildcard src/*.typ) $(SVG_OUTPUTS)
	typst compile $<

# HTML edition (experimental Typst bundle export): one page per chapter in html/_site/
html: html/_site/index.html

html/_site/index.html: html/main.typ html/layout.typ html/style.css $(wildcard html/fonts/*) $(wildcard src/*.typ) $(SVG_OUTPUTS)
	typst compile --root . --features html,bundle --format bundle html/main.typ html/_site

html/main.typ: lamv.typ html/gen.py $(wildcard src/*.typ)
	python3 html/gen.py

html-watch: html/main.typ $(SVG_OUTPUTS)
	typst watch --root . --features html,bundle --format bundle html/main.typ html/_site

TYPST_PACKAGE_PATH ?= $(shell typst info -f yaml | sed -n 's/^  package-path: //p')
EVAN_VERSION := 1.0.0
EVAN_URL := https://raw.githubusercontent.com/vEnhance/dotfiles/main/local/share/typst/packages/local/evan/$(EVAN_VERSION)
EVAN_FILES := typst.toml evan.typ template/main.typ
EVAN_DEST := $(TYPST_PACKAGE_PATH)/local/evan/$(EVAN_VERSION)

install-evan:
	@test -n "$(TYPST_PACKAGE_PATH)" || { echo "Typst package path couldn't be found!" >&2; exit 1; }
	@for f in $(EVAN_FILES); do \
		curl -fsSL --create-dirs -o "$(EVAN_DEST)/$$f" "$(EVAN_URL)/$$f" || exit 1; \
	done
	@echo "I've installed @local/evan:$(EVAN_VERSION) to $(EVAN_DEST)"

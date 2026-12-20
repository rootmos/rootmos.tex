CURRENT_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
export ROOT ?= $(CURRENT_DIR)
AUX ?= $(ROOT)/aux
OUTDIR ?= $(ROOT)

DEPS ?= $(ROOT)/tl.deps

find_documents = $(basename $(shell find $(1) -maxdepth 1 -type f -name "*.tex" -and -not -name "course.tex" -printf "%f\n"))
ifeq ($(strip $(DOCUMENTS)),)
DOCUMENTS = $(call find_documents, $(ROOT))
endif

draft: $(foreach doc, $(DOCUMENTS), $(doc).draft.pdf)
final: $(foreach doc, $(DOCUMENTS), $(doc).final.pdf)
all: $(foreach doc, $(DOCUMENTS), $(foreach type, draft final, $(doc).$(type).pdf))
.PHONY: all
.PHONY: draft final

MAKEFILE_DIR := $(shell dirname $(realpath $(lastword $(MAKEFILE_LIST))))
TOOLS = $(MAKEFILE_DIR)/tools
LATEXMKRC = $(MAKEFILE_DIR)/latexmkrc
LATEXMK = $(TEXHELP) -m -- -r $(LATEXMKRC) -pdflua -auxdir=$(AUX) -outdir=$(OUTDIR) -gt

QUICK ?= 1
ifeq ($(QUICK),1)
prereqs = %.tex $(AUX)/%.tex.wc $(AUX)/%.tex.build-info.lua | prepare
else
prereqs = %.tex $(AUX)/%.tex.wc $(AUX)/%.tex.build-info.lua FORCE | prepare
endif

%.pdf: $(call prereqs)
	$(LATEXMK) $<
%.final.pdf: $(call prereqs)
	$(LATEXMK) --jobname='%A.final' $<
%.draft.pdf: $(call prereqs)
	$(LATEXMK) --jobname='%A.draft' $<

.PRECIOUS: $(AUX)/%.wc
$(AUX)/%.wc: %
	$(TOOLS)/words -flua -o $@ $<

.PRECIOUS: $(AUX)/%.build-info.lua
$(AUX)/%.build-info.lua: %
	$(TOOLS)/build-info -l -o $@

export BINDER = $(AUX)/binder
.PHONY: binder
binder: $(patsubst %.bib.json,$(BINDER)/%/binder.lua,$(wildcard *.bib.json))
.PRECIOUS: $(BINDER)/%/binder.lua
$(BINDER)/%/binder.lua: %.bib.json
	$(TOOLS)/stdout -Lo $@ -- $(TOOLS)/fetch --manifest=$< --root=$(dir $@) download

$(AUX):
	@mkdir -p $@

prepare: binder deps $(LATEXMKRC) $(AUX)

TEXHELP_URL ?= https://raw.githubusercontent.com/rootmos/texhelp/refs/heads/master/texhelp
export TEXHELP_DOTDIR ?= $(ROOT)/.texhelp
export TEXHELP := $(TEXHELP_DOTDIR)/bin/texhelp

init: $(TEXHELP_DOTDIR)
reinit: deepclean init

$(LATEXMKRC):
	$(MAKEFILE_DIR)/latexmkrc.sh $(LATEXMKRC)

$(TEXHELP_DOTDIR):
	wget -O- $(TEXHELP_URL) | bash -s -- -i

DEPS_FLAG = $(AUX)/$(notdir $(DEPS)).flag
deps: init $(DEPS_FLAG)
$(DEPS_FLAG): $(wildcard $(DEPS)) $(MAKEFILE_DIR)/tl.deps | $(AUX)
	$(TEXHELP) -d $^
	@touch $@

update: init
	$(TEXHELP) -u

clean:
	rm -rf $(AUX)
ifneq ($(wildcard $(TEXHELP)),)
	$(TEXHELP) -z
endif

deepclean: clean
ifneq ($(wildcard $(TEXHELP)),)
	$(TEXHELP) -Z
endif
	rm -rf $(TEXHELP_DOTDIR)

.PHONY: FORCE
.PHONY: prepare
.PHONY: init reinit
.PHONY: deps update
.PHONY: clean deepclean

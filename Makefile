LATEXMK ?= latexmk

PAPER := seminar-paper
TALK  := slides

DOCS := paper/$(PAPER).tex talk/$(TALK).tex

DIFF_REV ?= $(shell git describe --tags --abbrev=0 HEAD^ 2>/dev/null)
DIFF     := $(PAPER)-diff-$(DIFF_REV)
DIFF_OLD := build/diff-old

.PHONY: all paper anonymous diff talk lint clean

all: paper talk

paper:
	cd paper && $(LATEXMK) $(PAPER).tex

anonymous:
	cd paper && $(LATEXMK) -jobname=$(PAPER)-anonymous -pretex='\def\anonymous{}' $(PAPER).tex

diff:
	rm -rf $(DIFF_OLD) && mkdir -p $(DIFF_OLD)
	git archive $(DIFF_REV) | tar -x -C $(DIFF_OLD)
	latexdiff --flatten --config="PICTUREENV=(?:picture|tikzpicture|tabular|DIFnomarkup)[\w\d*@]*" \
		$(DIFF_OLD)/paper/$(PAPER).tex paper/$(PAPER).tex > paper/$(DIFF).tex
	cd paper && $(LATEXMK) $(DIFF).tex

talk:
	cd talk && $(LATEXMK) $(TALK).tex

lint:
	chktex -q $(DOCS)

clean:
	cd paper && $(LATEXMK) -C $(PAPER).tex
	cd paper && $(LATEXMK) -C -jobname=$(PAPER)-anonymous $(PAPER).tex
	rm -rf $(DIFF_OLD) paper/$(PAPER)-diff-*
	cd talk && $(LATEXMK) -C $(TALK).tex

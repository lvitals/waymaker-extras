# docview -- viewer of documents, an example program of libquill
#
# The document engine (Quill, this tree: QUILL) reads the documents, the
# web engine (Sextant, SEXTANT) lays them out and libwings
# (installed by Waymaker) shows them: three libraries, each from its own
# tree, that docview links beside each other.
#
# Plain POSIX make; needs only a C99 compiler and libc.
#
#   make            build docview (builds libquill and libsextant first; libwings is the installed one)
#   make check      build and run the tests (also: make test)
#   make clean
#
# SPDX-License-Identifier: GPL-3.0-or-later

.POSIX:
.SUFFIXES:
.SUFFIXES: .c .o

CC = cc
CFLAGS = -std=c99 -O2 -g -Wall -Wextra -Wpedantic
LDFLAGS =
LIBS = -lm

# the libraries docview uses, each from its tree; libwings, a repository of its own, as
# Waymaker installs it under PREFIX (or: make WINGS_CFLAGS=... WINGS_LIBS=...)
PREFIX = /usr/local
WINGS_CFLAGS = -I$(PREFIX)/include
WINGS_LIBS = $(PREFIX)/lib/libwings.a
# the engines' trees, full paths given by libquill's Makefile (or: make QUILL=... SEXTANT=...)
SEXTANT =
QUILL =

CPPFLAGS_ALL = -D_POSIX_C_SOURCE=200809L -I. $(WINGS_CFLAGS) -I$(SEXTANT)/include \
	-I$(QUILL)/include $(CPPFLAGS)
# Quill before Sextant: the document engine builds on the web engine
LINK = $(WINGS_LIBS) $(QUILL)/libquill.a $(SEXTANT)/libsextant.a $(LIBS)
LINK_DEPS = $(QUILL)/libquill.a $(SEXTANT)/libsextant.a

OBJS = documentview.o platform.o pictures.o docfont.o
HEADERS = documentview.h platform.h docfont.h

# the engines' public headers: a change in them (a platform operation added) builds docview again
SEXTANT_API = $(SEXTANT)/include/Sextant/Sextant.h $(SEXTANT)/include/Sextant/SXDOM.h \
	$(SEXTANT)/include/Sextant/SXGraphics.h $(SEXTANT)/include/Sextant/SXLayout.h \
	$(SEXTANT)/include/Sextant/SXPlatform.h $(SEXTANT)/include/Sextant/SXRaster.h \
	$(SEXTANT)/include/Sextant/SXStyle.h $(SEXTANT)/include/Sextant/SXText.h \
	$(SEXTANT)/include/Sextant/SXUnicode.h
QUILL_API = $(QUILL)/include/Quill/Quill.h $(QUILL)/include/Quill/QLArchive.h \
	$(QUILL)/include/Quill/QLThumbnail.h

# the tests use libwings' harness (tests/test.h, testui.h, testfont.h, copied here)
TEST_CPPFLAGS =
TEST_HEADERS = tests/test.h tests/testui.h tests/testfont.h
TESTS = tests/test_archive tests/test_document tests/test_docfont tests/test_doctext \
	tests/test_documentview
TEST_OBJS = tests/test_archive.o tests/test_document.o tests/test_docfont.o tests/test_doctext.o \
	tests/test_documentview.o

all: docview

docview: docview.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ docview.o $(OBJS) $(LINK)

$(SEXTANT)/libsextant.a: FORCE
	cd $(SEXTANT) && $(MAKE) libsextant.a
$(QUILL)/libquill.a: FORCE
	cd $(QUILL) && $(MAKE) libquill.a
FORCE:
	@test -n "$(SEXTANT)" || { echo "SEXTANT is not set: build from the top Makefile, or make SEXTANT=/path/to/libsextant" >&2; exit 1; }
	@test -n "$(QUILL)" || { echo "QUILL is not set: build from the top Makefile, or make QUILL=/path/to/libquill" >&2; exit 1; }

docview.o $(OBJS): $(HEADERS) $(SEXTANT_API) $(QUILL_API)
$(TEST_OBJS): $(HEADERS) $(SEXTANT_API) $(QUILL_API) $(TEST_HEADERS)

.c.o:
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) -c -o $@ $<

tests/test_archive.o: tests/test_archive.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_archive.c
tests/test_document.o: tests/test_document.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_document.c
tests/test_docfont.o: tests/test_docfont.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_docfont.c
tests/test_doctext.o: tests/test_doctext.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_doctext.c
tests/test_documentview.o: tests/test_documentview.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_documentview.c

tests/test_archive: tests/test_archive.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_archive.o $(OBJS) $(LINK)
tests/test_document: tests/test_document.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_document.o $(OBJS) $(LINK)
tests/test_docfont: tests/test_docfont.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_docfont.o $(OBJS) $(LINK)
tests/test_doctext: tests/test_doctext.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_doctext.o $(OBJS) $(LINK)
tests/test_documentview: tests/test_documentview.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_documentview.o $(OBJS) $(LINK)

test: check

check: docview $(TESTS)
	@failed=0; for t in $(TESTS); do ./$$t || failed=1; done; \
	if [ $$failed -ne 0 ]; then echo "FAILED"; exit 1; fi; echo "all docview tests passed"

clean:
	rm -f docview docview.o $(OBJS) $(TESTS) $(TEST_OBJS)

.PHONY: all test check clean FORCE

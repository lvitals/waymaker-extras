# wmbrowser -- web browser, an example program of libsextant
#
# The web engine (Sextant, this tree: SEXTANT) parses and lays out the
# pages, libwings (installed by Waymaker) shows them; the program fetches
# them itself (fetch.c, loader.c), with OpenSSL for https: and threads
# for the loads. Each library is built in its own tree.
#
# Plain POSIX make; needs a C99 compiler, libc and OpenSSL.
#
#   make            build wmbrowser (builds libsextant first; libwings is the installed one)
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
# TLS for https: (fetch.c): OpenSSL, as pkg-config openssl names it
OPENSSL_LIBS = -lssl -lcrypto
# the loads run on threads (loader.c)
THREAD_LIBS = -pthread

# the libraries wmbrowser uses, each from its tree; libwings, a repository of its own, as
# Waymaker installs it under PREFIX (or: make WINGS_CFLAGS=... WINGS_LIBS=...)
PREFIX = /usr/local
WINGS_CFLAGS = -I$(PREFIX)/include
WINGS_LIBS = $(PREFIX)/lib/libwings.a
# the web engine's tree, a full path given by its Makefile (or: make SEXTANT=/path/to/libsextant)
SEXTANT =

CPPFLAGS_ALL = -D_POSIX_C_SOURCE=200809L -I. $(WINGS_CFLAGS) -I$(SEXTANT)/include $(CPPFLAGS)
LINK = $(WINGS_LIBS) $(SEXTANT)/libsextant.a $(OPENSSL_LIBS) $(THREAD_LIBS) $(LIBS)
LINK_DEPS = $(SEXTANT)/libsextant.a

OBJS = webview.o platform.o docfont.o fetch.o loader.o form.o
HEADERS = webview.h platform.h docfont.h fetch.h loader.h form.h

# the engine's public headers: a change in them (a platform operation added) builds wmbrowser again
SEXTANT_API = $(SEXTANT)/include/Sextant/Sextant.h $(SEXTANT)/include/Sextant/SXDOM.h \
	$(SEXTANT)/include/Sextant/SXGraphics.h $(SEXTANT)/include/Sextant/SXLayout.h \
	$(SEXTANT)/include/Sextant/SXPlatform.h $(SEXTANT)/include/Sextant/SXRaster.h \
	$(SEXTANT)/include/Sextant/SXStyle.h $(SEXTANT)/include/Sextant/SXText.h \
	$(SEXTANT)/include/Sextant/SXUnicode.h

# the tests use libwings' harness (tests/test.h, testui.h, testfont.h, copied here) and its
# fonts, installed with it
WINGS_FONTS = $(PREFIX)/share/fonts/waymaker
TEST_CPPFLAGS = -DWINGS_FONTS=\"$(WINGS_FONTS)\"
TEST_HEADERS = tests/test.h tests/testui.h tests/testfont.h
TESTS = tests/test_csslayout tests/test_webview tests/test_fetch
TEST_OBJS = tests/test_csslayout.o tests/test_webview.o tests/test_fetch.o

all: wmbrowser

wmbrowser: wmbrowser.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ wmbrowser.o $(OBJS) $(LINK)

$(SEXTANT)/libsextant.a: FORCE
	cd $(SEXTANT) && $(MAKE) libsextant.a
FORCE:
	@test -n "$(SEXTANT)" || { echo "SEXTANT is not set: build from the top Makefile, or make SEXTANT=/path/to/libsextant" >&2; exit 1; }

wmbrowser.o $(OBJS): $(HEADERS) $(SEXTANT_API)
$(TEST_OBJS): $(HEADERS) $(SEXTANT_API) $(TEST_HEADERS)

.c.o:
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) -c -o $@ $<

tests/test_csslayout.o: tests/test_csslayout.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_csslayout.c
tests/test_webview.o: tests/test_webview.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_webview.c
tests/test_fetch.o: tests/test_fetch.c
	$(CC) $(CFLAGS) $(CPPFLAGS_ALL) $(TEST_CPPFLAGS) -c -o $@ tests/test_fetch.c

tests/test_csslayout: tests/test_csslayout.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_csslayout.o $(OBJS) $(LINK)
tests/test_webview: tests/test_webview.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_webview.o $(OBJS) $(LINK)
tests/test_fetch: tests/test_fetch.o $(OBJS) $(LINK_DEPS)
	$(CC) $(LDFLAGS) -o $@ tests/test_fetch.o $(OBJS) $(LINK)

test: check

check: wmbrowser $(TESTS)
	@failed=0; for t in $(TESTS); do ./$$t || failed=1; done; \
	if [ $$failed -ne 0 ]; then echo "FAILED"; exit 1; fi; echo "all wmbrowser tests passed"

clean:
	rm -f wmbrowser wmbrowser.o $(OBJS) $(TESTS) $(TEST_OBJS)

.PHONY: all test check clean FORCE

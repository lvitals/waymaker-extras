# Waymaker Extras -- top level
#
# Plain POSIX make; needs only a C99 compiler and libc (wmbrowser: also OpenSSL).
# The example programs use libwings as Waymaker installs it, under PREFIX:
# install Waymaker first (its make install).
#
#   make            build libsextant, libquill and their examples (wmbrowser, docview)
#   make test       run every test suite (also: make check)
#   make install    the libraries, in PREFIX (default /usr/local)
#   make uninstall  the same PREFIX as install
#   make compile_commands   compile_commands.json, for the editors (clangd...): every file with
#                   the flags make builds it with (nothing is built)
#   make clean
#
# SPDX-License-Identifier: GPL-3.0-or-later

.POSIX:

# the compiler of every part (each says the same; make CC=... changes them all)
CC = cc
CFLAGS = -std=c99 -O2 -g -Wall -Wextra -Wpedantic
PREFIX = /usr/local
# libquill is given the web engine's tree as a full path: no part knows where the others are
IN = top=`pwd` &&
PASS = SEXTANT="$$top/libsextant"

all:
	cd libsextant && $(MAKE) all
	$(IN) cd libquill && $(MAKE) $(PASS) all
	cd libsextant && $(MAKE) examples PREFIX=$(PREFIX)
	$(IN) cd libquill && $(MAKE) $(PASS) examples PREFIX=$(PREFIX)

test: check

check:
	cd libsextant && $(MAKE) check
	$(IN) cd libquill && $(MAKE) $(PASS) check
	cd libsextant && $(MAKE) check-examples PREFIX=$(PREFIX)
	$(IN) cd libquill && $(MAKE) $(PASS) check-examples PREFIX=$(PREFIX)

install:
	cd libsextant && $(MAKE) install PREFIX=$(PREFIX)
	$(IN) cd libquill && $(MAKE) $(PASS) install PREFIX=$(PREFIX)

uninstall:
	$(IN) cd libquill && $(MAKE) $(PASS) uninstall PREFIX=$(PREFIX)
	cd libsextant && $(MAKE) uninstall PREFIX=$(PREFIX)

# what make would run (-n: nothing built but the tool; -B: every file), each command with the
# directory it runs in: LC_ALL=C keeps make's messages as the tool reads them
compile_commands: tools/compdb
	LC_ALL=C $(MAKE) -n -B all check | tools/compdb "$(CC)" >compile_commands.json.new
	mv -f compile_commands.json.new compile_commands.json

tools/compdb: tools/compdb.c
	$(CC) $(CFLAGS) -o $@ tools/compdb.c

clean:
	rm -f tools/compdb
	$(IN) cd libquill && $(MAKE) $(PASS) clean
	cd libsextant && $(MAKE) clean

.PHONY: all test check install uninstall compile_commands clean

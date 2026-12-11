# Waymaker Extras

Extra applications and libraries for Waymaker, kept apart
from the window manager and its toolkit.

Waymaker itself (the compositor, libwings and the programs in its `apps/`)
does not depend on anything here: these are optional additions that build
on top of it.

> **Status:** under development. There is no release date and no estimate
> for when it will be finished.

## Contents

```
waymaker-extras/
├── libsextant/   Sextant, the web engine (libsextant)
│   └── examples/wmbrowser/   a web browser on Sextant and libwings
├── libquill/     Quill, the document engine (libquill), on Sextant
│   └── examples/docview/     a document viewer on Quill, Sextant and libwings
└── docs/         design notes and guides of the engines
```

## Building

Plain POSIX make and a C99 compiler. This is a repository of its own: the
example programs use libwings as Waymaker installs it (`make install` in
Waymaker), found under `PREFIX`.

```
make                          # the libraries and their examples
make check                    # every test suite
make PREFIX=/opt/waymaker     # libwings installed elsewhere
make install PREFIX=/usr/local
make compile_commands         # compile_commands.json for the editors (clangd), nothing built
```

## License

GPL-3.0-or-later, as Waymaker. See [LICENSE](LICENSE).

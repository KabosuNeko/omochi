# dux-qt-runtime

A fork of Quickshell packaged as a library, `libdux-qt-runtime.so`. QML still says
`import Quickshell`; imports, pragmas, IPC, and command line options are the same.

## The qs command

The package has no executable. Each project builds its own `qs`, usually in its
install script, from this program:

```sh
printf '%s\n' '#include <dux-qt-runtime/dux_qt_runtime.h>' \
  'int main(int argc, char **argv) { return dqr_main(argc, argv); }' |
  cc -O2 -x c - -o qs -ldux-qt-runtime
```

So `pacman -Qo "$(command -v qs)"` finds no owner, and a missing `qs` means the
project's install step has not run, not a missing package. A library update needs
no rebuild while the `.so.0` name stays. Do not install the `quickshell` package to
get `qs`: it is another runtime.

## Version and documentation

```sh
qs --version                          # says "Quickshell 0.4.x": the fork's own numbering
pkg-config --modversion dux-qt-runtime
```

The fork's numbers are not Quickshell versions, and quickshell.org has no pages for
them. In this order:

1. The installed types, which are exact:
   `grep -rn 'name: "exclusionMode"' "$(pkg-config --variable=qmldir dux-qt-runtime)"`
2. `README.md` of https://github.com/duxlabs-dev/dux-qt-runtime at the tag
   `v<version>`: "QML additions" lists what only the fork has, and the introduction
   names the upstream version it is based on.
3. The quickshell.org pages for that upstream version (v0.3.2 for 0.4.89).

## Lint and run

- The types are in `/usr/share/dux-qt-runtime/qml`, not in Qt's QML directory, so
  `qmllint` alone cannot find them. The bundled helper adds that path. If the
  `quickshell` package is installed too, pass
  `--qml-root /usr/share/dux-qt-runtime/qml` so the fork's types win.
- Lint only sees types. Load the file with the project's own `qs` as well,
  as in "Runtime Validation" in `build-and-run.md`.
- In CI, install `dux-qt-runtime`, `qt6-declarative`, and a C compiler, build `qs`
  as above, and run the headless checks with `QT_QPA_PLATFORM=offscreen`.

---
name: quickshell
description: 'Build, lint, and troubleshoot Quickshell QML configurations or source builds. Use for shell.qml, Quickshell modules, qmllint setup, runtime validation, packaging, version-matched API guidance, and moving a shell between compositors and window managers (Hyprland, niri, Sway, X11). Also for shells that run on the dux-qt-runtime fork. Triggers: quickshell, dux-qt-runtime, qs, qmllint, qmlls, shell.qml, PanelWindow, IpcHandler, WlrLayershell, Quickshell.Services, libdux-qt-runtime, dqr_main.'
compatibility: opencode
---

# Quickshell

Build, lint, and run Quickshell-based desktop shells. Load this skill whenever
editing QML files that `import Quickshell.*`, debugging `qs.*` imports,
packaging a shell config, or adapting a shell across compositors.

## Core Workflow

1. Locate the project shape:
   - Config project: has `shell.qml` and QML files.
   - Source checkout: has Quickshell CMake files and usually `BUILD.md`.
   - Packaged config: has a named config intended for
     `$XDG_CONFIG_HOME/quickshell/<name>` or `$XDG_CONFIG_DIRS/quickshell/<name>`.
2. Read local project instructions first (`AGENTS.md`, `README`, docs,
   package metadata).
3. For QML edits, resolve this skill's absolute directory, keep the working
   directory at the target project, and run its `scripts/quickshell-qmllint`
   helper before treating `qmllint` import errors as real.
4. For runtime validation, load the managed config with `qs --path <dir>` or
   `qs --config <name>` in a real or nested compositor session.
5. For documentation or API work, detect the project's target version from its
   package metadata, lock files, source checkout, or `qs --version`. A `0.4.x`
   from `qs --version` is the dux-qt-runtime fork, not Quickshell 0.4. Use the
   matching official versioned docs. If the project has no version signal, use
   the latest stable release and state the version selected.
6. For source builds, use CMake/Ninja and install missing dependencies;
   disable an optional feature only when the config does not need it.

## Resources

- Read `references/linting.md` when linting QML, configuring `qmllint`/`qmlls`,
  or diagnosing missing `Quickshell` or `qs.*` type declarations.
- Read `references/build-and-run.md` when installing Quickshell, running a
  config, packaging a config, or building Quickshell from source.
- Read `references/dux-qt-runtime.md` when the project mentions dux-qt-runtime or
  `ldd "$(command -v qs)"` lists `libdux-qt-runtime`.
- Read `references/docs-map.md` when selecting version-matched official docs
  pages or type references.

## Fast Commands

From the target project root, set the resolved absolute skill directory and
lint all QML under the nearest `shell.qml` root:

```sh
quickshell_skill_dir="$HOME/.agents/skills/quickshell"
"$quickshell_skill_dir/scripts/quickshell-qmllint"
```

Lint a specific config root:

```sh
"$quickshell_skill_dir/scripts/quickshell-qmllint" --root "$PWD/qml"
```

Run a config for validation:

```sh
qs --path ./qml --no-duplicate
```

Build Quickshell source:

```sh
cmake -GNinja -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
cmake --install build
```

## Compositor Adaptation

Works everywhere, keep it: `Quickshell.Io`, `Quickshell.Services.*`, and
`PanelWindow` with `anchors`, `exclusiveZone`, `exclusionMode`, `aboveWindows`, and
`focusable`.

| Target | Workspaces and windows | Panels |
| --- | --- | --- |
| Hyprland | `Quickshell.Hyprland` | `WlrLayershell` attached properties |
| Sway, i3 | `Quickshell.I3` (`I3.workspaces`, `I3.dispatch(...)`) | as Hyprland on Sway, as X11 on i3 |
| niri | no module: one long-running `Process` with `niri msg --json event-stream`, one JSON object per line through `SplitParser`; actions through `niri msg action ...` | as Hyprland |
| Other X11 window managers | no module: what the window manager publishes, for example root window properties through `xprop -spy` | plain `PanelWindow`; everything in `Quickshell.Wayland`, such as `WlrLayershell` and `ToplevelManager`, is Wayland only |

Follow events instead of polling with a `Timer`. When moving a shell, remove the
old compositor's import and replace every use of it.

## Guardrails

- Prefer official docs matching the project's Quickshell version. Do not apply
  current APIs to an older pinned configuration without checking compatibility.
- Do not replace runtime `qs.*` imports with relative imports only to satisfy
  stock `qmllint`; create lint-only module maps instead.
- Treat plain `qmllint` failures about `Quickshell` or `qs.*` imports as setup
  failures until explicit import roots have been supplied.
- Validate UI/runtime behavior in an actual Wayland or X11 session when
  windows, panels, focus, IPC, or services are involved.
- Never restart or kill the running shell, or send keys or clicks to the user's
  session, without asking. It may be holding the lock screen.

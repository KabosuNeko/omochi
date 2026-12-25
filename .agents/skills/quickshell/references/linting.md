# Quickshell QML Linting

Use this reference for `qmllint`, `qmlls`, `qml-language-server`, and missing QML type declarations.

## Why Plain qmllint Fails

Stock `qmllint` often does not discover Quickshell modules automatically. It needs explicit QML import roots that contain Qt's modules, Quickshell's `qmldir` files, and generated `.qmltypes` files. Quickshell also treats every directory under `shell.qml` as a module (`qs.<path>`), which `qmllint` only understands where a `qmldir` file exists.

On Arch with Qt 5 installed, `/usr/bin/qmllint` is the Qt 5 one: it prints nothing and exits 255. Use `/usr/lib/qt6/bin/qmllint`.

Official docs for the current reference version:
- QML imports: https://quickshell.org/docs/v0.3.2/guide/qml-language/
- Installation and editor setup: https://quickshell.org/docs/v0.3.2/guide/install-setup/

Use the version-selection rules in `docs-map.md` for a project that targets a
different release.

## Preferred Command

Resolve this skill's absolute directory, keep the working directory at the
target project, then run the bundled helper against the nearest Quickshell
config root:

```sh
quickshell_skill_dir="$HOME/.agents/skills/quickshell"
"$quickshell_skill_dir/scripts/quickshell-qmllint"
```

When running elsewhere, pass an absolute root explicitly:

```sh
"$quickshell_skill_dir/scripts/quickshell-qmllint" \
  --root "/absolute/path/to/project/config/quickshell"
```

It:
- finds the Qt 6 `qmllint`;
- adds the common Qt, Quickshell, and dux-qt-runtime QML roots; put another one first with `--qml-root <dir>`;
- copies the config to a temporary directory and writes the missing `qmldir` files there, so singletons and `qs.*` imports resolve;
- prints paths of the original files.

The exit code is not a verdict: warnings alone exit 0. Read the output. Compare it with the output before your change; a dynamic QML shell always has some `[unqualified]` warnings.

For Nix, pass the store paths: `--qml-root "${quickshell}/lib/qt-6/qml" --qml-root "${qtdeclarative}/lib/qt-6/qml"`.

For a syntax check alone, `/usr/lib/qt6/bin/qmlformat <file> >/dev/null` needs no types.

## LSP Notes

Official Quickshell docs recommend `qmlls`, but note it has caveats and cannot
provide all Quickshell type documentation. In opencode projects, prefer
`qml-language-server` from `cushycush/qml-language-server` when the repository
already standardizes on it, and still keep `QMLLS_BUILD_DIRS` and
`QML_IMPORT_PATH` aligned with the lint import roots.

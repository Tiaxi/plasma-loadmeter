#!/usr/bin/env bash
# Usage: tools/check.sh [metadata|lint|test|install]...
set -euo pipefail

cd "$(dirname "$0")/.."
PKG=package
QT_BIN=${QT_BIN:-/usr/lib64/qt6/bin}

tool() {
    command -v "$1" 2>/dev/null || { [[ -x "$2/$1" ]] && echo "$2/$1"; } || {
        echo "error: $1 not found (looked in PATH and $2)" >&2
        return 1
    }
}

step_metadata() {
    echo "== metadata.json"
    jq -e '
        .KPackageStructure == "Plasma/Applet"
        and (.KPlugin.Id | type == "string" and test("^[a-z0-9.]+$"))
        and (.KPlugin.Name | type == "string" and length > 0)
        and (.KPlugin.Version | type == "string" and test("^[0-9]+(\\.[0-9]+)*$"))
        and (.KPlugin.License | type == "string" and length > 0)
    ' "$PKG/metadata.json" >/dev/null || {
        echo "metadata.json is missing a field or has an invalid one" >&2
        return 1
    }
}

step_lint() {
    echo "== qmllint"
    local qmllint
    qmllint=$(tool qmllint "$QT_BIN")
    # Plasma injects i18n into the QML context at runtime.
    "$qmllint" --import error --unqualified disable \
        "$PKG"/contents/ui/*.qml
}

step_test() {
    echo "== tests"
    local runner
    runner=$(tool qmltestrunner "$QT_BIN")
    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software "$runner" -input tests
}

step_install() {
    echo "== kpackagetool6 install"
    local tmp id
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' RETURN
    id=$(jq -r .KPlugin.Id "$PKG/metadata.json")
    # A throwaway home so this never touches a real installation.
    env HOME="$tmp" XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" \
        XDG_CACHE_HOME="$tmp/cache" \
        bash -c '
            kpackagetool6 -t Plasma/Applet -i "$1" &&
            kpackagetool6 -t Plasma/Applet --show "$2"
        ' _ "$PKG" "$id"
    [[ -f $tmp/data/plasma/plasmoids/$id/contents/ui/main.qml ]] || {
        echo "package did not install to the expected place" >&2
        return 1
    }
}

steps=("$@")
((${#steps[@]})) || steps=(metadata lint test install)
for s in "${steps[@]}"; do
    "step_$s"
done
echo "All checks passed."

#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"

if [ -n "${OSTEO_TEAM_ID+x}" ]; then
  team=$OSTEO_TEAM_ID
else
  team=7H4A6PWSPS
fi
build=${CI_BUILD_NUMBER:-1}
case "$team" in
  K7NUUHY6NB)
    echo "Refusing team K7NUUHY6NB" >&2
    exit 1
    ;;
  [A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9])
    ;;
  *)
    echo "OSTEO_TEAM_ID must be 10 uppercase letters or digits" >&2
    exit 1
    ;;
esac
case "$build" in
  ""|*[!0-9]*)
    echo "CI_BUILD_NUMBER must be a number" >&2
    exit 1
    ;;
esac

echo "DEVELOPMENT_TEAM=${team} CURRENT_PROJECT_VERSION=${build}"

version=2.47.0
expected=6ef12a3ef5327c2c713397f46d9160550f8b1cdc5c925cd884d65c77c9f696cd
curl -fsSL -o /tmp/xcodegen.zip "https://github.com/yonaskolb/XcodeGen/releases/download/${version}/xcodegen.zip"
echo "${expected}  /tmp/xcodegen.zip" | shasum -a 256 -c -
rm -rf /tmp/xcodegen-pin
mkdir -p /tmp/xcodegen-pin
unzip -q /tmp/xcodegen.zip -d /tmp/xcodegen-pin

bin=""
for candidate in $(find /tmp/xcodegen-pin -type f -name xcodegen); do
  bin=$candidate
  break
done
test -n "$bin"
chmod +x "$bin"
version_output=$("$bin" --version)
case "$version_output" in
  *"$version"*) ;;
  *)
    echo "unexpected xcodegen version: $version_output" >&2
    exit 1
    ;;
esac

tmp=$(mktemp "${root}/Local.xcconfig.XXXXXX")
cat > "$tmp" <<EOF
DEVELOPMENT_TEAM = ${team}
CURRENT_PROJECT_VERSION = ${build}
EOF
mv -f "$tmp" "${root}/Local.xcconfig"

"$bin" generate
test -d "${root}/OsteoPraxis.xcodeproj"

if [ "${CI_WORKFLOW:-}" = "Release to TestFlight" ]; then
  scheme="${root}/OsteoPraxis.xcodeproj/xcshareddata/xcschemes/OsteoPraxis.xcscheme"
  python3 - "$scheme" <<'PY'
import pathlib, sys
path = pathlib.Path(sys.argv[1])
text = path.read_text()
needle = 'buildConfiguration = "Release"'
archive = text.find("<ArchiveAction")
if archive < 0 or needle not in text[archive:]:
    sys.exit("ArchiveAction does not use the Release configuration")
updated = text[:archive] + text[archive:].replace(needle, 'buildConfiguration = "TestFlight"', 1)
path.write_text(updated)
PY
fi

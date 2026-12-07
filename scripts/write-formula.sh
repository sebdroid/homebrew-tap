#!/bin/bash
# write-formula.sh main|versioned <version> <url> <sha256>
# Writes Formula/sand.rb, or Formula/sand@<version>.rb, from templates/sand.rb.in and prints the file's path.
set -euo pipefail

kind=${1:-}
version=${2:-}
url=${3:-}
sha256=${4:-}

[[ ${version} =~ ^[0-9]+(\.[0-9]+)*$ ]] || {
  echo "version '${version}' must be digits and dots, such as 1.2.3" >&2; exit 1
}
[[ ${sha256} =~ ^[0-9a-f]{64}$ ]] || {
  echo "'${sha256}' is not a sha256" >&2; exit 1
}
[[ ${url} == https://* || ${url} == file:///* ]] || {
  echo "'${url}' must start with https:// or file:///" >&2; exit 1
}
[[ ${url} != *[[:space:]\|\"\\]* ]] || {
  echo "'${url}' has a character a formula's url cannot take" >&2; exit 1
}

case ${kind} in
  main)
    class=Sand
    file=Formula/sand.rb
    keg_only=
    ;;
  versioned)
    # Homebrew names the class of name@1.2.3 NameAT123.
    class="SandAT${version//./}"
    file="Formula/sand@${version}.rb"
    keg_only='  keg_only :versioned_formula'
    ;;
  *)
    echo "the first argument must be main or versioned" >&2
    exit 1
    ;;
esac

# Homebrew reads the version from a release's URL itself, and its audit refuses a version line that only repeats it.
version_line="  version \"${version}\""
if [[ ${version} == *.* && ${url} == https://github.com/*/releases/download/v"${version}"/* ]]; then
  version_line=
fi

root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${root}/Formula"
awk -v keg_only="${keg_only}" -v version_line="${version_line}" '
  $0 == "@VERSION_LINE@" { if (version_line != "") print version_line; next }
  $0 == "@KEG_ONLY@" { if (keg_only != "") { print ""; print keg_only } print ""; next }
  { print }
' "${root}/templates/sand.rb.in" | sed \
  -e "s|@CLASS@|${class}|" \
  -e "s|@URL@|${url}|" \
  -e "s|@SHA256@|${sha256}|" \
  >"${root}/${file}"
echo "${file}"

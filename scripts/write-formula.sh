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
    conflicts=
    ;;
  versioned)
    # Homebrew names the class of name@1.2.3 NameAT123.
    class="SandAT${version//./}"
    file="Formula/sand@${version}.rb"
    conflicts='  conflicts_with "sebdroid/tap/sand", because: "both install the sand command"'
    ;;
  *)
    echo "the first argument must be main or versioned" >&2
    exit 1
    ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${root}/Formula"
# A version's formula links the same command as the newest one, so it says the two cannot be installed together.
awk -v conflicts="${conflicts}" '
  $0 == "@CONFLICTS@" { if (conflicts != "") { print ""; print conflicts } print ""; next }
  { print }
' "${root}/templates/sand.rb.in" | sed \
  -e "s|@CLASS@|${class}|" \
  -e "s|@URL@|${url}|" \
  -e "s|@VERSION@|${version}|" \
  -e "s|@SHA256@|${sha256}|" \
  >"${root}/${file}"
echo "${file}"

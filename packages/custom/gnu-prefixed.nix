# This package has GNU tools with a "g" before each name, for example gsed. The names
# without a "g" stay with the macOS tools, because scripts for macOS need those.
{ runCommand, findutils, gnumake, gnused }:
runCommand "gnu-prefixed" { } ''
  mkdir -p $out/bin
  for tool in ${findutils}/bin/{find,xargs,locate,updatedb} ${gnumake}/bin/make ${gnused}/bin/sed; do
    ln -s "$tool" "$out/bin/g$(basename "$tool")"
  done
''

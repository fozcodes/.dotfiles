# GNU tools with a "g" before each name, as in Homebrew. The macOS tools keep
# their own names because scripts for macOS need them.
{ runCommand, findutils, gnumake, gnused }:
runCommand "gnu-prefixed" { } ''
  mkdir -p $out/bin
  for tool in ${findutils}/bin/{find,xargs,locate,updatedb} ${gnumake}/bin/make ${gnused}/bin/sed; do
    ln -s "$tool" "$out/bin/g$(basename "$tool")"
  done
''

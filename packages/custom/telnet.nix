# GNU inetutils has many commands. This package shows only telnet, because the other
# commands, such as ping, replace the macOS commands.
{ runCommand, inetutils }:
runCommand "telnet-${inetutils.version}" { } ''
  mkdir -p $out/bin
  ln -s ${inetutils}/bin/telnet $out/bin/telnet
''

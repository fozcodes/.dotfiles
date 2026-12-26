# Link only telnet. The other commands in GNU inetutils hide the macOS ones, such as ping.
{ runCommand, inetutils }:
runCommand "telnet-${inetutils.version}" { } ''
  mkdir -p $out/bin
  ln -s ${inetutils}/bin/telnet $out/bin/telnet
''

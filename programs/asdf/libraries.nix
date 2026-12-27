# The libraries that ASDF needs to compile Python and Erlang, in one directory.
{ lib, buildEnv, bzip2, gdbm, gettext, libb2, libffi, libyaml, mpdecimal, ncurses, openblas, openssl
, readline, sqlite, tcl-8_6, tk-8_6, unixodbc, wxwidgets_3_2, xz, zlib, zstd }:
let
  libraries = [
    bzip2 gdbm gettext libb2 libffi libyaml mpdecimal ncurses openblas openssl
    readline sqlite tcl-8_6 tk-8_6 unixodbc wxwidgets_3_2 xz zlib zstd
  ];
in
buildEnv {
  name = "asdf-libraries";
  paths = lib.concatMap (library: lib.unique [
    (lib.getBin library)
    (lib.getLib library)
    (lib.getDev library)
  ]) libraries;
  pathsToLink = [ "/bin" "/include" "/lib" ];
  ignoreCollisions = true;
}

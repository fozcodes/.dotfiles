# Leaf shows documents in the terminal. Nix has a package with the name leaf, but
# that is a different program. To update Leaf, change the version and the hashes.
{ lib, stdenv, fetchurl, autoPatchelfHook, alsa-lib }:
let
  version = "0.22.2";
  releases = {
    aarch64-darwin = { target = "aarch64-apple-darwin"; hash = "sha256-dOdZl+Exg6YJ0BALUxu6Dcghk4qwkqzMxqpwJQuFEpY="; };
    x86_64-linux = { target = "x86_64-unknown-linux-gnu"; hash = "sha256-9v84NgBzjIGg7GHGMIES6yeD8Hw6b8AYX11ixhDFaSo="; };
    aarch64-linux = { target = "aarch64-unknown-linux-gnu"; hash = "sha256-j/nKOYW/w6HeiBwpoyby+jrcnqdoeNAGTaHx3rAP4Wc="; };
  };
  release = releases.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "leaf";
  inherit version;
  src = fetchurl {
    url = "https://github.com/DeepanshuMishraa/leaf/releases/download/v${version}/leaf-${release.target}.tar.gz";
    inherit (release) hash;
  };
  sourceRoot = ".";
  nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ alsa-lib stdenv.cc.cc.lib ];
  dontStrip = true; # This step removes the macOS signature.
  installPhase = ''
    runHook preInstall
    install -Dm755 "$(find . -type f -name leaf | head -n 1)" $out/bin/leaf
    runHook postInstall
  '';
  meta = {
    description = "Reader for documents, web articles, and diffs in the terminal";
    homepage = "https://leaf.dipxsy.app";
    license = lib.licenses.mit;
    mainProgram = "leaf";
    platforms = lib.attrNames releases;
  };
}

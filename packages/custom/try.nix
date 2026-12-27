# try makes temporary project folders. Nix has a package with the name try, but that
# is a different program. To update try, change the version and the hash.
{ lib, stdenvNoCC, fetchFromGitHub, makeWrapper, ruby }:
stdenvNoCC.mkDerivation rec {
  pname = "try";
  version = "1.9.0";
  src = fetchFromGitHub {
    owner = "tobi";
    repo = "try";
    tag = "v${version}";
    hash = "sha256-rzcCouTGp0MCOnnxXnxRN8QTaOtNd/FGJsNCsr8xmWw=";
  };
  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  # "try init" prints a shell function. The function must use the Ruby from Nix.
  postPatch = ''
    substituteInPlace try.rb --replace-fail "/usr/bin/env ruby" "${lib.getExe ruby}"
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/try $out/bin
    cp -r try.rb lib VERSION $out/share/try/
    makeWrapper ${lib.getExe ruby} $out/bin/try --add-flags $out/share/try/try.rb
    runHook postInstall
  '';
  meta = {
    description = "Manager for temporary project directories";
    homepage = "https://github.com/tobi/try";
    license = lib.licenses.mit;
    mainProgram = "try";
  };
}

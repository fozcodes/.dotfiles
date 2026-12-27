# To update this package, make a new package-lock.json from the new version. Then
# change the version and the two hashes.
{ lib, buildNpmPackage, fetchurl }:
buildNpmPackage rec {
  pname = "playwright-cli";
  version = "0.1.27";
  src = fetchurl {
    url = "https://registry.npmjs.org/@playwright/cli/-/cli-${version}.tgz";
    hash = "sha256-iOHOI/TTa7LwEG+UoGPF6cUSxO1bSYRi8GjsA794idU=";
  };
  postPatch = "cp ${./package-lock.json} package-lock.json";
  npmDepsHash = "sha256-PtdMnw7YPBPtYQg1Qhh4hTeLAalTIREnnRpbzGF1MP8=";
  npmFlags = [ "--omit=dev" "--ignore-scripts" ];
  dontNpmBuild = true;
  meta = {
    description = "Command line for Playwright browser automation";
    homepage = "https://playwright.dev";
    license = lib.licenses.asl20;
    mainProgram = "playwright-cli";
  };
}

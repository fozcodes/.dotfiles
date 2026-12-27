# This is version 3. Its authors do not correct security problems in it. Version 4
# needs an account.
{ lib, buildNpmPackage, fetchurl }:
buildNpmPackage rec {
  pname = "serverless";
  version = "3.40.0";
  src = fetchurl {
    url = "https://registry.npmjs.org/serverless/-/serverless-${version}.tgz";
    hash = "sha512-6vUSIUqBkhZeIpFz0howqKlT1BNjYxOrucvvSICKCEsxVS9MbTJokGkykDrpr/k4Io3WI8tcvrf25+U5Ynf3lw==";
  };
  postPatch = "cp ${./package-lock.json} package-lock.json";
  npmDepsHash = "sha256-VZyLG8H9uUfmbPVDkcUcxh4jsgs5sHBUpwVtWBO3Gq8=";
  npmFlags = [ "--omit=dev" "--ignore-scripts" ];
  dontNpmBuild = true;
  meta = {
    description = "Framework for serverless applications";
    homepage = "https://github.com/serverless/serverless";
    license = lib.licenses.mit;
    mainProgram = "serverless";
  };
}

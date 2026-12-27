# xsv has no active maintainer. xan and qsv are its successors.
{ lib, rustPlatform, fetchFromGitHub }:
rustPlatform.buildRustPackage rec {
  pname = "xsv";
  version = "0.13.0";
  src = fetchFromGitHub {
    owner = "BurntSushi";
    repo = "xsv";
    tag = version;
    hash = "sha256-hYAnLzpOZe//xNWgUxrc9LTAbh2tk+1Ly1nlaga3YZ8=";
  };
  cargoHash = "sha256-am57QF0Txg2QjuA3AW59EJ6rh4svq3eWVx0tZrvrzao=";
  meta = {
    description = "Command-line tools for CSV files";
    homepage = "https://github.com/BurntSushi/xsv";
    license = with lib.licenses; [ mit unlicense ];
    mainProgram = "xsv";
  };
}

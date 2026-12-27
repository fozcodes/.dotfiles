# thefuck has no active maintainer and does not support Python 3.12 or later.
{ lib, fetchFromGitHub, python311 }:
python311.pkgs.buildPythonApplication rec {
  pname = "thefuck";
  version = "3.32";
  pyproject = true;
  src = fetchFromGitHub {
    owner = "nvbn";
    repo = "thefuck";
    tag = version;
    hash = "sha256-bRCy95owBJaxoyCNQF6gEENoxCkmorhyKzZgU1dQN6I=";
  };
  # Remove a pip version check and a startup shortcut. Both need parts of
  # setuptools that no longer exist.
  postPatch = ''
    sed -i -e '/^import pkg_resources/d' -e '/^import fastentrypoints/d' -e '/^try:/,/^    pass/d' setup.py
  '';
  build-system = [ python311.pkgs.setuptools ];
  dependencies = with python311.pkgs; [ colorama decorator psutil pyte six ];
  doCheck = false; # The tests need old versions of test libraries.
  pythonImportsCheck = [ "thefuck" ];
  meta = {
    description = "Corrects the previous console command";
    homepage = "https://github.com/nvbn/thefuck";
    license = lib.licenses.mit;
    mainProgram = "thefuck";
  };
}

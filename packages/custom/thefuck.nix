# The authors of thefuck do not update it. It does not work with Python 3.12 or later,
# so this package uses Python 3.11.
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
  # These lines in setup.py need parts of setuptools that no longer exist. thefuck
  # works without them.
  postPatch = ''
    sed -i -e '/^import pkg_resources/d' -e '/^import fastentrypoints/d' -e '/^try:/,/^    pass/d' setup.py
  '';
  build-system = [ python311.pkgs.setuptools ];
  dependencies = with python311.pkgs; [ colorama decorator psutil pyte six ];
  doCheck = false; # The tests need old versions of other libraries.
  pythonImportsCheck = [ "thefuck" ];
  meta = {
    description = "Corrects the previous console command";
    homepage = "https://github.com/nvbn/thefuck";
    license = lib.licenses.mit;
    mainProgram = "thefuck";
  };
}

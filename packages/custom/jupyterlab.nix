# This package has JupyterLab and Python. It shows only the jupyter commands. It hides
# its python command, because each project uses its own version of Python.
{ runCommand, python3 }:
let
  environment = python3.withPackages (packages: [ packages.jupyterlab packages.ipykernel ]);
in
runCommand "jupyterlab-${python3.pkgs.jupyterlab.version}" { } ''
  mkdir -p $out/bin
  ln -s ${environment}/bin/jupyter* $out/bin/
''

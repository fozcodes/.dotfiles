# JupyterLab with a Python kernel. Link only the jupyter commands, so that this
# Python does not hide the Python of a project.
{ runCommand, python3 }:
let
  environment = python3.withPackages (packages: [ packages.jupyterlab packages.ipykernel ]);
in
runCommand "jupyterlab-${python3.pkgs.jupyterlab.version}" { } ''
  mkdir -p $out/bin
  ln -s ${environment}/bin/jupyter* $out/bin/
''

####### PYTHON BULLSHIT #######
#set python pretty print on everywhere... even though it only works sometimes
set -x TBVACCINE 1

# ASDF uses these variables when it compiles Python and Erlang. The libraries come from
# Nix. programs/asdf/default.nix makes this folder.
set -l libraries $HOME/.local/share/asdf-libraries
if test -d $libraries
  set -gx LDFLAGS "-L$libraries/lib"
  set -gx CPPFLAGS "-I$libraries/include"
  set -gx PKG_CONFIG_PATH "$libraries/lib/pkgconfig"

  # Python
  set -gx PYTHON_BUILD_SKIP_HOMEBREW 1
  set -gx TCLTK_CFLAGS "-I$libraries/include"
  set -gx TCLTK_LIBS "-L$libraries/lib -ltcl8.6 -ltk8.6"
  set -gx PYTHON_CONFIGURE_OPTS "--with-openssl=$libraries --with-tcltk-includes='$TCLTK_CFLAGS' --with-tcltk-libs='$TCLTK_LIBS'"

  # Erlang
  set -gx KERL_CONFIGURE_OPTIONS "--with-ssl=$libraries --with-odbc=$libraries --with-wx-config=$libraries/bin/wx-config --without-javac"

  # NumPy and SciPy, if pip compiles them
  set -gx OPENBLAS $libraries
  set -gx NPY_LAPACK_ORDER openblas
  set -gx NPY_BLAS_ORDER openblas

  # The Apple build tools can be newer than macOS. They then contain functions that
  # macOS does not have. Old versions of Python stop when they use these functions.
  set -gx ac_cv_func_pipe2 no
  set -gx ac_cv_func_dup3 no
  set -gx ac_cv_func_accept4 no
end

# search for a activate.fish file UP THE DIRECTORY TREE, starting from the current folder.
# if found, execute it.
# Intended for automatically switching to the python  virtual environment on entering the
# directories.  Can put in other initialization stuff.
function cd --description 'change directory - fish overload'

  builtin cd $param $argv

  emit fish_prompt

  if set -q VIRTUAL_ENV
    source "$VIRTUAL_ENV/bin/activate.fish"
    echo "Activated virtualenv: $VIRTUAL_ENV"
    return
  end

  set -l check_dir (pwd)
  # if myInit.fish is found in the home directory:
  if test -f "$check_dir/activate.fish"
    source $check_dir/myInit.fish
    echo "executed: source $check_dir/activate.fish"
    return
  end

  # Look up the directory tree for activate.fish:
  set check_dir (string split -r -m 1 / $check_dir)[1]

  while test $check_dir
    if test -f "$check_dir/activate.fish"
      source $check_dir/myInit.fish
      echo "executed: source $check_dir/activate.fish"
      break;
    else
      set check_dir (string split -r -m 1 / $check_dir)[1]
    end  # if ... else ...
  end  # while
end  # function


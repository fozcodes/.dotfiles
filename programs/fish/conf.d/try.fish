# Set up try, which makes temporary project directories.
if status is-interactive; and type -q try
  try init ~/Code/tries | source
end

# try makes temporary project folders. This command adds the try function to Fish.
if status is-interactive; and type -q try
  try init ~/Code/tries | source
end

# Turns Bluetooth off when the Mac sleeps and on when it wakes.
{ config, lib, pkgs, ... }:
let
  setPower = state: "${lib.getExe pkgs.blueutil} --power ${state}";
in
{
  config = lib.mkIf (builtins.elem "bluetooth-sleep" config.machine.features) {
    home.packages = [ pkgs.blueutil ];
    launchd.agents.bluetooth-sleep = {
      enable = true;
      config = {
        ProgramArguments = [
          "${pkgs.sleepwatcher}/bin/sleepwatcher"
          "-V"
          "-s" (setPower "0")
          "-w" (setPower "1")
        ];
        KeepAlive = true;
        RunAtLoad = true;
      };
    };
  };
}

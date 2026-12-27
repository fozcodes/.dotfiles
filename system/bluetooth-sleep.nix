# This feature turns Bluetooth off when the Mac sleeps. It turns Bluetooth on when the
# Mac wakes.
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

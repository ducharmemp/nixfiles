{ flake }:
let
  host = flake.nixosConfigurations.rincewind.config;
  home = flake.homeConfigurations."matt@rincewind".config;
  service = home.systemd.user.services.dms;
  binds = home.wayland.windowManager.niri.settings.binds;
  dms = "${home.programs.dank-material-shell.package}/bin/dms";
  pair = observed: expected: { inherit observed expected; };
in
{
  hostNiri = pair host.programs.niri.enable true;
  cosmicDesktop = pair host.services.desktopManager.cosmic.enable true;
  cosmicGreeter = pair host.services.displayManager.cosmic-greeter.enable true;
  defaultSession = pair host.services.displayManager.defaultSession "cosmic";
  homeNiri = pair home.wayland.windowManager.niri.enable true;
  dmsEnabled = pair home.programs.dank-material-shell.enable true;
  dmsStartup = pair home.programs.dank-material-shell.systemd.enable true;
  dmsPartOf = pair service.Unit.PartOf [ "niri.service" ];
  dmsAfter = pair service.Unit.After [ "niri.service" ];
  dmsWantedBy = pair service.Install.WantedBy [ "niri.service" ];
  hostOwnsUnits = pair home.wayland.windowManager.niri.systemd.enable false;
  hostOwnsPortals = pair home.wayland.windowManager.niri.portalPackage null;
  xwayland = pair home.wayland.windowManager.niri.xwaylandSatellitePackage.pname "xwayland-satellite";
  validateConfig = pair home.wayland.windowManager.niri.checkConfig true;
  terminal = pair binds."Mod+Return".spawn [ "ghostty" ];
  launcher = pair binds."Mod+Space".spawn [ dms "ipc" "call" "spotlight" "toggle" ];
  lock = pair binds."Super+Alt+L".spawn [ dms "ipc" "call" "lock" "lock" ];
  clipboard = pair binds."Mod+V".spawn [ dms "ipc" "call" "clipboard" "toggle" ];
  notifications = pair binds."Mod+N".spawn [ dms "ipc" "call" "notifications" "toggle" ];
  powerMenu = pair binds."Mod+X".spawn [ dms "ipc" "call" "powermenu" "toggle" ];
  mux = pair binds."Super+M".spawn [ dms "ipc" "call" "mux" "toggle" ];
  volumeUp = pair binds."XF86AudioRaiseVolume".spawn [ dms "ipc" "call" "audio" "increment" "3" ];
  volumeDown = pair binds."XF86AudioLowerVolume".spawn [ dms "ipc" "call" "audio" "decrement" "3" ];
  mute = pair binds."XF86AudioMute".spawn [ dms "ipc" "call" "audio" "mute" ];
  micMute = pair binds."XF86AudioMicMute".spawn [ dms "ipc" "call" "audio" "micmute" ];
  brightnessUp = pair binds."XF86MonBrightnessUp".spawn [ dms "ipc" "call" "brightness" "increment" "5" "" ];
  brightnessDown = pair binds."XF86MonBrightnessDown".spawn [ dms "ipc" "call" "brightness" "decrement" "5" "" ];
  lockedMediaKeys = pair (builtins.all (key: binds.${key}._props.allow-when-locked) [
    "XF86AudioRaiseVolume" "XF86AudioLowerVolume" "XF86AudioMute" "XF86AudioMicMute"
    "XF86MonBrightnessUp" "XF86MonBrightnessDown"
  ]) true;
  otherHosts = pair (builtins.all (name:
    !(flake.nixosConfigurations.${name}.config.programs.niri.enable or false)
  ) (builtins.filter (name: name != "rincewind") (builtins.attrNames flake.nixosConfigurations))) true;
  otherHomes = pair (builtins.all (name:
    let config = flake.homeConfigurations.${name}.config;
    in !(config.wayland.windowManager.niri.enable or false)
      && !(config.programs.dank-material-shell.enable or false)
  ) (builtins.filter (name: name != "matt@rincewind") (builtins.attrNames flake.homeConfigurations))) true;
}

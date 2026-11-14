{ inputs, ... }:
{
  flake.homeModules.niri =
    { config, lib, options, ... }:
    let
      dms = [ (lib.getExe config.programs.dank-material-shell.package) "ipc" "call" ];
    in
    {
      imports = [ inputs.dms.homeModules.dank-material-shell ];

      programs.dank-material-shell = {
        enable = true;
        package = options.programs.dank-material-shell.package.default.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            substituteInPlace $out/share/quickshell/dms/Modals/Common/InputModal.qml \
              --replace-fail '            onTextEdited: root.inputText = text
                        onAccepted: root.confirmAndClose()' '            onTextEdited: root.inputText = text'
          '';
        });
        systemd = {
          enable = true;
          target = "niri.service";
        };
      };

      wayland.windowManager.niri = {
        enable = true;
        systemd.enable = false;
        portalPackage = null;
        settings = {
          input.touchpad = {
            tap = { };
            natural-scroll = { };
          };
          layout.gaps = 12;
          prefer-no-csd = { };
          binds = {
            "Mod+Return".spawn = [ "ghostty" ];
            "Mod+Space".spawn = dms ++ [ "spotlight" "toggle" ];
            "Mod+N".spawn = dms ++ [ "notifications" "toggle" ];
            "Mod+V".spawn = dms ++ [ "clipboard" "toggle" ];
            "Mod+X".spawn = dms ++ [ "powermenu" "toggle" ];
            "Super+Alt+L".spawn = dms ++ [ "lock" "lock" ];
            "Mod+Shift+Slash".show-hotkey-overlay = { };
            "Mod+Q".close-window = { };
            "Mod+O".toggle-overview = { };
            "Mod+Left".focus-column-left = { };
            "Mod+Right".focus-column-right = { };
            "Mod+Up".focus-window-up = { };
            "Mod+Down".focus-window-down = { };
            "Mod+Shift+Left".move-column-left = { };
            "Mod+Shift+Right".move-column-right = { };
            "Mod+Shift+Up".move-window-up = { };
            "Mod+Shift+Down".move-window-down = { };
            "Mod+Page_Up".focus-workspace-up = { };
            "Mod+Page_Down".focus-workspace-down = { };
            "Mod+Shift+Page_Up".move-column-to-workspace-up = { };
            "Mod+Shift+Page_Down".move-column-to-workspace-down = { };
            "Mod+F".maximize-column = { };
            "Mod+Shift+F".fullscreen-window = { };
            "Mod+C".center-column = { };
            "Print".screenshot = { };
            "Mod+Shift+E".quit = { };
            "XF86AudioRaiseVolume" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "audio" "increment" "3" ];
            };
            "XF86AudioLowerVolume" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "audio" "decrement" "3" ];
            };
            "XF86AudioMute" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "audio" "mute" ];
            };
            "XF86AudioMicMute" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "audio" "micmute" ];
            };
            "XF86MonBrightnessUp" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "brightness" "increment" "5" "" ];
            };
            "XF86MonBrightnessDown" = {
              _props.allow-when-locked = true;
              spawn = dms ++ [ "brightness" "decrement" "5" "" ];
            };
            "Super+M".spawn = dms ++ [ "mux" "toggle" ];
          };
        };
      };
    };
}

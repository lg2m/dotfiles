# Window rules every Hyprland session gets. Components add their own layer
# rules (bar, notifications, launcher) next to the feature.
{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.my.hyprland.enable {
    my.hyprland.windowRules = [
      {
        name = "suppress-maximize";
        match.class = ".*";
        suppress_event = "maximize";
      }
      {
        name = "float-utilities";
        match.class = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager|com.saivert.pwvucontrol|hyprland-share-picker|xdg-desktop-portal-gtk)$";
        float = true;
        center = true;
        size = "900 600";
      }
      {
        name = "float-dialogs";
        match.title = "^(Open File|Open Folder|Save As|Select a File|Choose Files|File Upload|Library)(.*)$";
        float = true;
        center = true;
      }
      {
        name = "pip";
        match.title = "^(Picture-in-Picture|Picture in picture)$";
        float = true;
        pin = true;
        keep_aspect_ratio = true;
        move = "monitor_w-window_w-32 monitor_h-window_h-32";
        size = "640 360";
      }
      {
        name = "games-no-decor";
        match.content = "game";
        no_blur = true;
        no_shadow = true;
        no_anim = true;
      }
      {
        name = "fix-xwayland-drags";
        match = {
          class = "^$";
          title = "^$";
          xwayland = true;
          float = true;
          fullscreen = false;
          pin = false;
        };
        no_focus = true;
      }
    ];
  };
}

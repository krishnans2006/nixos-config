{
  settings = {
    disable_auto_updates = false;
    enableNeteaseTranslation = false;
    fullscreen = false;
    global_media_hotkeys = false;
    lyrics = [ "NetEase" "lrclib.net" ];
    maximized = true;
    mediaSession = false;
    playbackType = "web";
    theme = "dark";
    window_enable_tray = true;
    window_exit_to_tray = true;
    window_minimize_to_tray = false;
    window_start_minimized = true;
    window_window_bar_style = "linux";
  };

  servers.default = {
    lock = true;
    name = "Navidrome";
    type = "navidrome";
    url = "https://music.krishy.dev";
  };
}

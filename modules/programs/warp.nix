{
  flake.modules.homeManager.warp = {
    programs.warp-terminal = {
      enable = true;
      settings.appearance.icon.app_icon = "holographic";
      settings.appearance.text.font_size = 19.0;
    };
  };
}

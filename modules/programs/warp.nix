{
  flake.modules.homeManager.warp = {
    programs.warp-terminal = {
      enable = true;
      settings.appearance.text.font_size = 19.0;
    };
  };
}

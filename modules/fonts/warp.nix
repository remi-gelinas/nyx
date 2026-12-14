{
  flake.modules.homeManager.fonts-warp =
    { config, ... }:
    {
      programs.warp-terminal.settings.appearance.text = {
        font_name = config.fonts.monospace.family;
        ai_font_name = config.fonts.proportional.family;
        match_ai_font = false;
        ligature_rendering_enabled = true;
      };
    };
}

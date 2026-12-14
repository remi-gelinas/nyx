{
  flake.modules.homeManager.nord-warp =
    { config, pkgs, ... }:
    let
      dataDir =
        if pkgs.stdenv.hostPlatform.isDarwin then
          "${config.home.homeDirectory}/.warp"
        else
          "${config.xdg.dataHome}/warp-terminal";
      theme.custom = {
        name = "Nord";
        path = "${dataDir}/themes/nord.yaml";
      };
    in
    {
      programs.warp-terminal = {
        # Warp's standard Nord palette: https://github.com/warpdotdev/themes/blob/main/standard/nord.yaml
        themes.nord = {
          name = "Nord";
          accent = "#81A1C1";
          background = "#2E3440";
          details = "darker";
          foreground = "#D8DEE9";
          terminal_colors = {
            normal = {
              black = "#3B4252";
              red = "#BF616A";
              green = "#A3BE8C";
              yellow = "#EBCB8B";
              blue = "#81A1C1";
              magenta = "#B48EAD";
              cyan = "#88C0D0";
              white = "#E5E9F0";
            };
            bright = {
              black = "#4C566A";
              red = "#BF616A";
              green = "#A3BE8C";
              yellow = "#EBCB8B";
              blue = "#81A1C1";
              magenta = "#B48EAD";
              cyan = "#8FBCBB";
              white = "#ECEFF4";
            };
          };
        };

        settings.appearance.themes = {
          inherit theme;
          system_theme = false;
          # Cloud sync can restore follow-system mode independently of the theme.
          selected_system_themes = {
            dark = theme;
            light = theme;
          };
        };
      };
    };
}

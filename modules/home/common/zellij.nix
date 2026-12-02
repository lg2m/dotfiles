{ lib, config, ... }:
let
  cfg = config.my.zellij;
  inherit (config.my.theme) rgb name;
  black = [
    0
    0
    0
  ];

  # Zellij's component theme: each component has a base/background and four
  # emphasis colours. Mapped from Rosé Pine roles (or a literal [ r g b ]).
  col = c: if builtins.isList c then c else rgb.${c};
  component = base: background: e0: e1: e2: e3: {
    base = col base;
    background = col background;
    emphasis_0 = col e0;
    emphasis_1 = col e1;
    emphasis_2 = col e2;
    emphasis_3 = col e3;
  };
  text = background: component "text" background "rose" "foam" "pine" "iris";
in
{
  options.my.zellij.enable = lib.mkEnableOption "zellij terminal multiplexer, themed from my.theme";

  config = lib.mkIf cfg.enable {
    programs.zellij = {
      enable = true;
      enableZshIntegration = false;
      settings = {
        show_startup_tips = false;
        show_release_notes = false;
        theme = name;
        ui = {
          pane_frames = {
            rounded_corners = true;
            hide_session_name = true;
          };
        };
      };
      themes.${name}.themes.${name} = {
        text_unselected = text "highlightLow";
        text_selected = text "highlightMed";
        ribbon_selected = component "highlightLow" "pine" "gold" "rose" "iris" "foam";
        ribbon_unselected = component "base" "text" "gold" "rose" "iris" "foam";
        table_title = component "pine" black "rose" "foam" "pine" "iris";
        table_cell_selected = text "highlightMed";
        table_cell_unselected = text "highlightLow";
        list_selected = text "highlightMed";
        list_unselected = text "highlightLow";
        frame_selected = component "pine" black "rose" "foam" "iris" black;
        frame_highlight = component "rose" black "rose" "rose" "rose" "rose";
        exit_code_success = component "pine" black "foam" "highlightLow" "iris" "pine";
        exit_code_error = component "love" black "gold" black black black;
        multiplayer_user_colors = {
          player_1 = rgb.iris;
          player_2 = rgb.pine;
          player_3 = rgb.rose;
          player_4 = rgb.gold;
          player_5 = rgb.foam;
          player_6 = rgb.love;
          player_7 = black;
          player_8 = black;
          player_9 = black;
          player_10 = black;
        };
      };
    };
  };
}

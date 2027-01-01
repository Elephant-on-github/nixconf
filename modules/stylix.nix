# Wallpaper-driven system theming.
# Leaving stylix.base16Scheme unset makes Stylix generate the base16 palette
# from the wallpaper; see /etc/stylix/palette.html after rebuilding.
{ pkgs, ... }:

{
  stylix = {
    enable = true;
    image = ../assets/olympus.png;
    polarity = "dark";

    fonts = {
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font Mono";
      };
    };

    opacity.terminal = 0.975;
  };
}

{ pkgs, ... }:

{
  home.packages = with pkgs; [
    deepseek-harness
    rustdesk-flutter
    freecad-wayland
    davinci-resolve-studio
    gimp
    photocraft
    soundcraft
  ];
}

{ pkgs, ... }:

{
  home.packages = with pkgs; [
    deepseek-harness
    rustdesk-flutter
    #pince
    freecad-wayland
    davinci-resolve-studio
    gimp
  ];
}

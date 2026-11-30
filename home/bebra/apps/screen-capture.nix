{ pkgs, ... }:

{
  # --- Noctalia Screen Toolkit + bebra/snip (github.com/Bebra-1337/snip) ---
  home.packages = with pkgs; [
    slurp
    hyprpicker
    (tesseract.override {
      enableLanguages = [
        "eng"
        "rus"
      ];
    })
    imagemagick
    zbar
    ffmpeg
    bc
    # gpu-screen-recorder — системный: programs.gpu-screen-recorder (modules/system/desktop-apps.nix)
    translate-shell
    wayfreeze # snip: заморозка экрана под меню
  ];
}

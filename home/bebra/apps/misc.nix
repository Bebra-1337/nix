{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Extra tools
    satty
    remmina

    # --- Phone (KDE Connect + noctalia phone-operate) ---
    scrcpy
    android-tools
    sshfs
    glib # gdbus — плагин опрашивает KDE Connect по D-Bus
    zenity # диалог выбора файла в плагине

    # --- Noctalia plugin: nix-search ---
    nix-search-tv # поиск по nixpkgs/NixOS/Home Manager/NUR из лаунчера

    # --- Music ---
    soundcloud-rpc

    # --- Soundboard ---
    # soundpad # отключено при переезде: инпут git+file в flake.nix закомментирован

    # --- Torrents ---
    qbittorrent

    # --- MineCraft ---
    prismlauncher

    # --- Utilities ---
    sops
    age
    ssh-to-age
    celluloid # GTK4-плеер на базе mpv
    loupe # image viewer (GTK4)
    obs-studio
    ayugram-desktop
  ];
}

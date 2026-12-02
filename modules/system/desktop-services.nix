{ username, ... }:

{
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.xserver.enable = true;
  services.gvfs.enable = true;

  # Home Manager активируется на загрузке system-сервисом, в окружении которого
  # нет XDG_RUNTIME_DIR. В этом окружении активация dconf запускает gvfsd, а тот
  # монтирует legacy ~/.gvfs (фолбэк, когда XDG_RUNTIME_DIR не задан), падает
  # (SIGSEGV) и оставляет «мёртвый» FUSE-монт — Thunar и другие GTK-приложения
  # потом ругаются: Failed to open directory ... /home/<user>/.gvfs:
  # Connection refused. Отключаем FUSE только для этого сервиса: в реальной
  # сессии gvfs монтируется в /run/user/<uid>/gvfs как обычно.
  systemd.services."home-manager-${username}".environment.GVFS_DISABLE_FUSE = "1";

  # Secret Service для Noctalia (ключ шифрования clipboard/calendar) и др. приложений.
  # PAM разблокирует keyring "Login" паролем, введённым в noctalia-greeter (greetd).
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false; # SSH-агент уже задан через programs.ssh.startAgent (ssh.nix)
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true; # GUI для управления keyring (Passwords and Keys)
  services.tumbler.enable = true;
}

{ pkgs, ... }:

{
  # gvfs и tumbler устанавливаются автоматически через services.*.enable
  environment.systemPackages = with pkgs; [
    wget
    curl
    vim
    file
    ffmpegthumbnailer
    libgsf
    kdiskmark
  ];

  # KAuth-хелпер KDiskMark (dev.jonmagon.kdiskmark.helperinterface) должен быть
  # зарегистрирован в системной шине D-Bus, иначе GUI падает с "The name is not activatable".
  services.dbus.packages = [ pkgs.kdiskmark ];
}

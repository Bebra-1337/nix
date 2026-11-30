{ pkgs, ... }:

let
  # Форк gitlab:lobstermane/evangelion-ui-plymouth: кадры масштабируются под экран
  evangelion-ui-plymouth = pkgs.stdenvNoCC.mkDerivation {
    pname = "evangelion-ui-plymouth";
    version = "1.1";
    src = ../../hosts/BEBRA-PC/themes/evangelion-ui;
    installPhase = ''
      dir=$out/share/plymouth/themes/evangelion-ui
      mkdir -p $dir
      cp evangelion-ui.script $dir/
      tar -xzf images.tar.gz -C $dir/
      substitute evangelion-ui.plymouth $dir/evangelion-ui.plymouth \
        --replace-fail "EVANGELION_UI_PATH" "$out"
    '';
  };
in
{
  boot = {
    consoleLogLevel = 0;
    loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev";
        useOSProber = true;
        splashImage = null;
        theme = ../../hosts/BEBRA-PC/themes/CyberGRUB-2077;
      };
    };
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      # udev.log_level действует в initrd, udev.log_priority — в основной системе
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "systemd.show_status=false"
      "nvidia_drm.modeset=1"
      "nvidia_drm.fbdev=1"
      # "mitigations=off" # удалено: уязвимость к Spectre/Meltdown без ощутимого прироста на десктопе
    ];
    kernelPackages = pkgs.linuxPackages_latest;
    tmp.cleanOnBoot = true;

    plymouth = {
      enable = true;
      theme = "evangelion-ui";
      themePackages = [ evangelion-ui-plymouth ];
    };
  };
}

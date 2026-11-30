{ pkgs, username, ... }:

{
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "input"
      "plugdev"
      "libvirtd"
      "ydotool"
      "i2c"
    ];
  };

  programs.zsh.enable = true;
}

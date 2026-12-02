{ pkgs, ... }:

{
  # PipeWire — modern low-latency audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
    # services.pipewire.jack.enable НЕ включаем: опция deprecated, потому что
    # она глобально примешивает LD_LIBRARY_PATH с libjack от PipeWire (impurity).
    # Вместо неё — pw-jack из pipewire.jack: JACK-приложение запускается как
    # `pw-jack <app>` и получает тот же pipewire-JACK, но только на свой процесс.
  };

  environment.systemPackages = [ pkgs.pipewire.jack ];

  # Disable PulseAudio (replaced by PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  # Realtime priority for audio apps that set it directly (sfizz in SoundCraft)
  security.pam.loginLimits = [
    { domain = "@audio"; item = "rtprio";  type = "-"; value = "95"; }
    { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
  ];
}

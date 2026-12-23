# Audeze Maxwell (Xbox dongle): the dongle has two stereo playback devices,
# game (hw:Dongle,0) and chat (hw:Dongle,1), mixed by the headset's balance
# wheel. PipeWire's stock ALSA profiles only use device 0, so the chat one
# is added as its own sink. Send voice apps (vesktop) to "Maxwell Chat".
_:

{
  services.pipewire = {
    extraConfig.pipewire."91-maxwell-chat"."context.objects" = [
      {
        factory = "adapter";
        args = {
          "factory.name" = "api.alsa.pcm.sink";
          "node.name" = "maxwell-chat";
          "node.description" = "Maxwell Chat";
          "media.class" = "Audio/Sink";
          "api.alsa.path" = "hw:Dongle,1";
          "audio.channels" = 2;
          "audio.position" = "FL,FR";
        };
        # Created once at PipeWire start: the dongle must be plugged in then
        # (or restart pipewire after plugging it).
        flags = [ "nofail" ];
      }
    ];

    wireplumber.extraConfig."51-maxwell-game"."monitor.alsa.rules" = [
      {
        matches = [
          { "node.name" = "~alsa_output.usb-Audeze_LLC_Audeze_Maxwell_XBOX_Dongle_*"; }
        ];
        actions.update-props."node.description" = "Maxwell Game";
      }
    ];
  };
}

# No speech synthesis: NixOS enables speech-dispatcher on every graphical system, with
# almost 700 MB of voices. Only screen readers and read-aloud features need it.
{
  flake.modules.nixos.speech.services.speechd.enable = false;
}

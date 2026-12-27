{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        dejavu_fonts
        liberation_ttf
        nerd-fonts.jetbrains-mono
        nerd-fonts.meslo-lg
        nerd-fonts.fantasque-sans-mono
      ];
    };
}

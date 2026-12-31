# Limine boot loader with Secure Boot, and compressed swap.
{
  flake.modules.nixos.boot =
    { pkgs, ... }:
    let
      # The original is 4K: a smaller copy saves space on /boot and loads faster.
      wallpaper = pkgs.runCommand "limine-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
        magick ${pkgs.noctalia}/share/noctalia/assets/noctalia-wallpaper.png \
          -resize 1920x1080 -strip -depth 8 PNG24:$out
      '';
    in
    {
      boot.tmp.cleanOnBoot = true;
      boot.loader = {
        efi.canTouchEfiVariables = true;
        limine = {
          enable = true;
          maxGenerations = 10;
          style = {
            # Same wallpaper as the greeter and the desktop.
            wallpapers = [ wallpaper ];
            # Colors of Noctalia's default dark palette, copied from its source
            # (src/theme/builtin_palettes.cpp) because the package doesn't export them.
            interface = {
              brandingColor = "f7e9a8";
              helpColor = "a3b6eb";
              helpColorBright = "f7e9a8";
            };
            graphicalTerminal = {
              # The first byte is the transparency: half, so the wallpaper shows through.
              background = "8015162e";
              foreground = "ece9f4";
              brightBackground = "42476c";
              brightForeground = "f5f1fa";
              palette = "292b49;e78b9d;a5d19c;f3e09d;a3b6eb;c3a4dd;96d2cc;dbd9e8";
              brightPalette = "8589ac;f3a0b0;b8e1b1;faebb4;b9c8f5;d5b8ec;ade3dc;f5f1fa";
            };
          };
          # Limine is signed with own keys, created in /var/lib/sbctl on the first
          # installation. It checks its menu, the kernels and the initrds against
          # hashes stored in the signed binary. The keys must be enrolled in the
          # firmware by hand, see README.md.
          secureBoot = {
            enable = true;
            autoGenerateKeys = true;
          };
        };
      };
      environment.systemPackages = [ pkgs.sbctl ];
      # Without the enrolled keys, the next rebuild would sign Limine with new ones and the
      # firmware would refuse it.
      persist.directories = [ "/var/lib/sbctl" ];

      # Compressed RAM swap, used before the disk swap declared in disk.nix.
      zramSwap.enable = true;
    };
}

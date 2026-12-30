# Default applications. Set system-wide and not through Home Manager, so that
# ~/.config/mimeapps.list stays writable (Noctalia's default-apps plugin uses it)
# and takes precedence.
{
  flake.modules.nixos.default-apps =
    { lib, ... }:
    {
      xdg.mime.defaultApplications = lib.genAttrs [
        "application/json"
        "application/toml"
        "application/x-shellscript"
        "application/x-yaml"
        "application/xml"
        "text/css"
        "text/html"
        "text/javascript"
        "text/markdown"
        "text/x-c++hdr"
        "text/x-c++src"
        "text/x-chdr"
        "text/x-csrc"
        "text/x-go"
        "text/x-java"
        "text/x-lua"
        "text/x-python"
        "text/x-rust"
      ] (_: "org.neovim.nvim.desktop");
    };
}

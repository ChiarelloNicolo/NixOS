{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        firefox
        keepassxc
        vscode-fhs
        meld
        pavucontrol
        zenity
        wl-clipboard
      ];
    };
}

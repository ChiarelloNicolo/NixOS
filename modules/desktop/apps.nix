{
  flake.modules.nixos.apps.persist.home = [
    ".config/Code/User"
    ".config/keepassxc"
    ".vscode"
  ];

  flake.modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        keepassxc
        vscode-fhs
        meld
        pavucontrol
        zenity
        wl-clipboard
      ];
    };
}

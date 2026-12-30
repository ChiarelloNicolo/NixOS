{
  flake.modules.nixos.noctalia =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # phone-connect
        glib # gdbus
        sshfs
        (python3.withPackages (ps: [ ps.pygobject3 ])) # messaging helper
        # file-search
        jq
        ncdu
        ripgrep
        # default-apps
        xdg-utils
      ];
    };

  flake.modules.homeManager.noctalia = {
    programs.noctalia.settings = {
      plugin_settings."nightwatch75/file-search".show_hidden = true;
      plugins.enabled = [
        "noctalia/umbriel-companion"
        "noctalia/notes"
        "noctalia/translator"
        "noctalia/kaomoji"
        "thaer99ob/default-apps"
        "nightwatch75/file-search"
        "icefish/phone-connect"
      ];
    };
  };
}

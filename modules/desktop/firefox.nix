# Firefox, with uBlock Origin installed through policies.
{
  flake.modules.nixos.firefox = {
    persist.home = [ ".config/mozilla" ];

    programs.firefox = {
      enable = true;
      # Unlike a Home Manager profile, policies leave the existing profile as it is.
      policies.ExtensionSettings."uBlock0@raymondhill.net" = {
        # Installed by default, but can still be disabled. Firefox keeps it updated.
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
      };
    };
  };
}

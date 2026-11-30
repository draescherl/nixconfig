{ lib, ... }:
let
  # Locked preferences are greyed out in the settings pages.
  lockedPrefs = {
    "browser.contentblocking.category" = "standard";
    "browser.search.suggest.enabled" = true;
    "browser.toolbars.bookmarks.visibility" = "always";
    "browser.translations.automaticallyPopup" = false;
    "browser.urlbar.suggest.clipboard" = false;
    "dom.security.https_only_mode" = true;
    "mod.remove-tab-x.scope" = "all";
    "network.dns.disablePrefetch" = true;
    "network.http.speculative-parallel-limit" = 0;
    "network.prefetch-next" = false;
    "privacy.donottrackheader.enabled" = true;
    "signon.rememberSignons" = false;
    "zen.pinned-tab-manager.restore-pinned-tabs-to-pinned-url" = true;
    "zen.theme.color-prefs.use-workspace-colors" = false;
    "zen.urlbar.behavior" = "float";
    "zen.view.compact.color-sidebar" = false;
    "zen.view.compact.color-toolbar" = false;
    "zen.view.compact.enable-at-startup" = false;
    "zen.view.compact.hide-toolbar" = true;
    "zen.view.show-newtab-button-border-top" = true;
    "zen.view.show-newtab-button-top" = false;
    "zen.view.window.scheme" = 0;
    "zen.workspaces.force-container-workspace" = true;
    "zen.workspaces.separate-essentials" = false;

    # Sync would otherwise bring back state from other devices.
    "services.sync.engine.addons" = false;
    "services.sync.engine.prefs" = false;
    "services.sync.engine.workspaces" = false;
  };
in
{
  programs.zen-browser = {
    policies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
      DontCheckDefaultBrowser = true;
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;

      # These pages and modes can change or bypass what is declared here.
      BlockAboutConfig = true;
      BlockAboutProfiles = true;
      DisableProfileImport = true;
      DisableProfileRefresh = true;
      DisableSafeMode = true;
    };

    extraPrefs = lib.concatStrings (
      lib.mapAttrsToList (
        name: value: "lockPref(${builtins.toJSON name}, ${builtins.toJSON value});\n"
      ) lockedPrefs
    );
  };
}

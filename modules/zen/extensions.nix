{ lib, ... }:
let
  # Maps an extension id to its addons.mozilla.org slug.
  mkExtensions = lib.mapAttrs (
    _: slug: {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      installation_mode = "force_installed";
    }
  );
in
{
  programs.zen-browser.policies.ExtensionSettings = {
    "*".installation_mode = "blocked";
  }
  // mkExtensions {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "addon@darkreader.org" = "darkreader";
    "{d634138d-c276-4fc8-924b-40a0ea21d284}" = "1password-x-password-manager";
    "78272b6fa58f4a1abaac99321d503a20@proton.me" = "proton-pass";
    "{61a05c39-ad45-4086-946f-32adb0a40a9d}" = "linkding-extension";
    "myallychou@gmail.com" = "youtube-recommended-videos";
    "@contain-facebook" = "facebook-container";
  };
}

{ lib, ... }:
let
  mkEngines = lib.mapAttrs (
    name: engine: {
      inherit name;
      urls = [ { template = engine.url; } ];
      definedAliases = [ engine.alias ];
    }
  );
in
{
  programs.zen-browser.profiles.default.search = {
    force = true;
    default = "google";
    order = [
      "google"
      "ddg"
    ];
    engines = {
      google.metaData.alias = "gg";
      ddg.metaData.alias = "dd";
      qwant.metaData.hidden = true;
      wikipedia.metaData.hidden = true;
    }
    // mkEngines {
      "GitLab" = {
        alias = "gl";
        url = "https://gitlab.corp.clever-cloud.com/search?search={searchTerms}";
      };
      "CC Admin" = {
        alias = "cc";
        url = "https://admin.clever-cloud.com/magicsearch?query={searchTerms}";
      };
      "NixOS packages" = {
        alias = "np";
        url = "https://search.nixos.org/packages?query={searchTerms}";
      };
      "NixOS options" = {
        alias = "no";
        url = "https://search.nixos.org/options?query={searchTerms}";
      };
      "Home Manager options" = {
        alias = "hm";
        url = "https://home-manager-options.extranix.com/?query={searchTerms}";
      };
      "postgresqlco.nf" = {
        alias = "pg";
        url = "https://postgresqlco.nf/doc/en/param/{searchTerms}";
      };
    };
  };
}

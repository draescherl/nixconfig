{ lib, ... }:
let
  # Zen needs a stable UUID per space and per pin. Deriving it from the name
  # avoids writing them by hand. Renaming an entry recreates it.
  mkId =
    name:
    let
      h = builtins.hashString "sha256" name;
      part = start: len: builtins.substring start len h;
    in
    "${part 0 8}-${part 8 4}-4${part 12 3}-8${part 15 3}-${part 18 12}";

  # Tabs are ordered by position across the whole profile, so each list of
  # pins gets its own offset.
  mkPins =
    offset: extra: tabs:
    lib.listToAttrs (
      lib.imap1 (i: tab: {
        name = tab.title;
        value = extra // {
          id = mkId tab.title;
          url = tab.url;
          position = offset + i;
        };
      }) tabs
    );

  mkSpaces = lib.mapAttrs (name: space: { id = mkId name; } // space);

  personal = 1;
  work = 2;
in
{
  programs.zen-browser.profiles.default = {
    spacesForce = true;
    pinsForce = true;

    spaces = mkSpaces {
      perso = {
        position = 1000;
        icon = "🚀";
        container = personal;
        theme = {
          opacity = 0.3;
          colors = [
            {
              red = 207;
              green = 207;
              blue = 207;
              lightness = 50;
            }
          ];
        };
      };
      work = {
        position = 2000;
        icon = "⛅";
        container = work;
        theme = {
          opacity = 0.5;
          colors = [
            {
              red = 46;
              green = 52;
              blue = 64;
              custom = true;
              lightness = 50;
            }
          ];
        };
        pins = mkPins 100 { container = work; } [
          {
            title = "PagerDuty";
            url = "https://admin.clever-cloud.com/tools/misc/pagerduty/incident?status=opened&scope=dbaas&userName=";
          }
          {
            title = "Weekly";
            url = "https://outline.corp.clever.cloud/doc/weekly-jt4yC6YV0m";
          }
        ];
      };
    };

    pins =
      mkPins 0
        {
          isEssential = true;
          container = personal;
        }
        [
          {
            title = "Spotify";
            url = "https://open.spotify.com/";
          }
          {
            title = "YouTube";
            url = "https://www.youtube.com/";
          }
          {
            title = "Claude";
            url = "https://claude.ai/new";
          }
          {
            title = "Proton Mail";
            url = "https://mail.proton.me/u/0/inbox";
          }
          {
            title = "UniFi";
            url = "https://unifi.ui.com/";
          }
          {
            title = "TrueNAS";
            url = "https://nas.draescher.fr/ui/dashboard";
          }
          {
            title = "Docs";
            url = "https://docs.draescher.fr/home";
          }
          {
            title = "Dashboard";
            url = "https://dash.draescher.fr/";
          }
          {
            title = "Linkding";
            url = "https://linkding.draescher.fr/bookmarks";
          }
        ];
  };
}

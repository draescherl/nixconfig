let
  accelAlt = {
    accel = true;
    alt = true;
  };
in
{
  # Workspace switching uses the AZERTY number row.
  programs.zen-browser.profiles.default.keyboardShortcuts = [
    {
      id = "zen-workspace-switch-1";
      key = "&";
      modifiers = accelAlt;
    }
    {
      id = "zen-workspace-switch-2";
      key = "É";
      modifiers = accelAlt;
    }
    {
      id = "zen-workspace-switch-3";
      key = "\"";
      modifiers = accelAlt;
    }
    {
      id = "zen-workspace-switch-4";
      key = "'";
      modifiers = accelAlt;
    }
    {
      id = "zen-workspace-backward";
      key = "q";
      modifiers = accelAlt;
    }
    {
      id = "zen-workspace-forward";
      key = "e";
      modifiers = accelAlt;
    }
    {
      id = "zen-compact-mode-toggle";
      key = "c";
      modifiers = accelAlt;
    }
    {
      id = "zen-toggle-sidebar";
      key = "b";
      modifiers.alt = true;
    }
  ];
}

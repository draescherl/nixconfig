{ username, ... }: {
  security.polkit.extraConfig = ''
    polkit.addRule(function (action, subject) {
      if (
        (action.id == "org.freedesktop.resolve1.set-dns-servers" ||
         action.id == "org.freedesktop.resolve1.set-domains" ||
         action.id == "org.freedesktop.resolve1.revert") &&
        subject.user == "${username}"
      ) {
        return polkit.Result.YES;
      }
    });
  '';
}

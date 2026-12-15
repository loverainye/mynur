{
  fetchurl,
  jetbrains,
  lib,
  intellij-idea ? jetbrains.idea,
}:

let
  buildNumber = "263.8311.190";
in
intellij-idea.overrideAttrs (finalAttrs: previousAttrs: {
  version = "2026.3.1";

  src = fetchurl {
    url = "https://download.jetbrains.com/idea/idea-${finalAttrs.version}.tar.gz";
    hash = "sha256-TH0mvZJB4Yj2pBnCLSLOCFEP0KdpSJVzYmmHvtFepPU=";
  };

  # Older nixpkgs installs the launchers as idea and idea-remote-dev-server.
  postInstall = (previousAttrs.postInstall or "") + lib.optionalString (previousAttrs.pname == "idea") ''
    ln -s idea "$out/bin/intellij-idea"
    ln -s idea-remote-dev-server "$out/bin/intellij-idea-remote-dev-server"
  '';

  passthru = (previousAttrs.passthru or { }) // { inherit buildNumber; };

  meta = previousAttrs.meta // {
    mainProgram = "intellij-idea";
    platforms = [ "x86_64-linux" ];
  };
})

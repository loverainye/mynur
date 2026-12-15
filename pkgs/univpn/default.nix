{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  coreutils,
  findutils,
  gawk,
  gnugrep,
  iproute2,
  makeDesktopItem,
  nettools,
  procps,
  psmisc,
  python3,
  qt5,
  unzip,
}:

let
  runtimePath = lib.makeBinPath [
    coreutils
    findutils
    gawk
    gnugrep
    iproute2
    nettools
    procps
    psmisc
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "univpn";
  version = "10781.21.0.0831";

  src = fetchurl {
    url = "https://download.leagsoft.com/download/UniVPN/linux/univpn-linux-64-${finalAttrs.version}.zip";
    hash = "sha256-IxXojrMln3ghXnekF2gEjRD2xVQJcLBCunah8SEHzZ8=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    python3
    qt5.wrapQtAppsHook
    unzip
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    qt5.qtbase
    qt5.qtsvg
  ];

  dontBuild = true;
  dontConfigure = true;
  dontStrip = true;
  dontWrapQtApps = true;

  unpackPhase = ''
    runHook preUnpack

    # The vendor ZIP contains a shell installer with a tarball after line 257.
    mkdir univpn
    unzip -p "$src" "univpn-linux-amd64-${finalAttrs.version}.run" \
      | tail -n +258 \
      | tar -xz --no-same-permissions -C univpn
    cd univpn

    runHook postUnpack
  '';

  postPatch = ''
    python3 ${./relocate.py}
    substituteInPlace language/{1033,2052}/l_UILabel.ini \
      --replace-fail /usr/local/UniVPN/certificate /run/univpn/certificate
  '';

  installPhase = ''
    runHook preInstall

    # Use nixpkgs Qt libraries and plugins and let Nix manage upgrades.
    rm -r lib plugins
    rm qt.conf UniVPNUpdate UniVPNA.sh install_x64.sh uninstall.sh
    rm image/UniVPN.desktop image/UniVPNA.desktop
    substituteInPlace sysconfig.ini \
      --replace-fail "ClientDetectLatestVersion = 1" "ClientDetectLatestVersion = 0"
    chmod 0755 UniVPN promote/UniVPNPromoteService serviceclient/UniVPNCS

    mkdir -p "$out/libexec/univpn"
    cp -R . "$out/libexec/univpn"
    install -Dm644 image/logo.png "$out/share/pixmaps/univpn.png"

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath "$out/libexec/univpn/serviceclient"
  '';

  postFixup = ''
    appDir="$out/libexec/univpn"
    makeQtWrapper "$appDir/UniVPN" "$out/bin/univpn" \
      --chdir "$appDir" \
      --prefix PATH : "${runtimePath}"

    for helper in promote/UniVPNPromoteService serviceclient/UniVPNCS; do
      makeWrapper "$appDir/$helper" "$appDir/wrappers/$(basename "$helper")" \
        --chdir /run/univpn \
        --set PATH "${runtimePath}"
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "univpn";
      desktopName = "UniVPN";
      comment = "Leagsoft enterprise VPN client";
      exec = "univpn";
      icon = "univpn";
      startupWMClass = "UniVPN";
      categories = [ "Network" "RemoteAccess" ];
    })
  ];

  meta = {
    description = "Leagsoft enterprise VPN client";
    homepage = "https://www.leagsoft.com/doc/article/103197.html";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "univpn";
  };
})

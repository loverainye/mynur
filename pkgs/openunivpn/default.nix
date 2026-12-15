{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  python3,
  iproute2,
  openresolv,
  systemd,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openunivpn";
  version = "1.1.13";

  src = fetchFromGitHub {
    owner = "tsaitang404";
    repo = "openunivpn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1EQi7xaz2wQ311fderN+A3VhEu1wvmVgO7kmRcYVxPY=";
  };

  nativeBuildInputs = [ makeWrapper ];
  nativeCheckInputs = [ openresolv python3 ];
  dontConfigure = true;
  dontBuild = true;

  postPatch = ''
    substituteInPlace dns_backend.py \
      --replace-fail /usr/bin/ip ${lib.getExe' iproute2 "ip"} \
      --replace-fail /usr/bin/systemctl ${lib.getExe' systemd "systemctl"}
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    python3 -B -m unittest discover -s tests -v
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    appDir="$out/libexec/openunivpn"
    install -Dm644 client.py config.py dns_backend.py -t "$appDir"
    install -Dm644 README.md -t "$out/share/doc/openunivpn"
    install -Dm644 LICENSE "$out/share/licenses/openunivpn/LICENSE"
    makeWrapper "${lib.getExe python3}" "$out/bin/openunivpn" \
      --add-flags "$appDir/client.py" \
      --prefix PATH : "${lib.makeBinPath [ iproute2 ]}" \
      --suffix PATH : "${lib.makeBinPath [ openresolv ]}"

    unit="$out/lib/systemd/system/openunivpn.service"
    install -Dm644 openunivpn.service "$unit"
    # The administrator provides the runtime configuration with credentials.
    sed -i -e '/^# 首次启动/d' -e '/^ExecStartPre=/d' "$unit"
    substituteInPlace "$unit" \
      --replace-fail '/usr/bin/python3 /opt/openunivpn/client.py' "$out/bin/openunivpn" \
      --replace-fail '/usr/bin/python3 /opt/openunivpn/dns_backend.py' "${lib.getExe python3} $appDir/dns_backend.py"

    install -Dm644 ${./config.conf.example} "$out/share/openunivpn/config.conf.example"

    runHook postInstall
  '';

  meta = {
    description = "Command-line SSL VPN client for the H3C SecPath UniVPN protocol";
    homepage = "https://github.com/tsaitang404/openunivpn";
    license = lib.licenses.unfree // {
      shortName = "openunivpn";
      fullName = "OpenUniVPN license for research and study";
      url = "https://github.com/tsaitang404/openunivpn/blob/v${finalAttrs.version}/LICENSE";
    };
    platforms = lib.platforms.linux;
    mainProgram = "openunivpn";
  };
})

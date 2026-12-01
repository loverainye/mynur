{ stdenvNoCC, fetchurl, lib }:

stdenvNoCC.mkDerivation rec {
  pname = "honk";
  version = "0.1.0-beta.7";

  src = fetchurl {
    url = "https://github.com/daeuniverse/honk/releases/download/v${version}/honk-core-v${version}-x86_64-unknown-linux-musl-full.tar.gz";
    hash = "sha256-nz0iSo3OOPfhUcYUB6tu3bPHoYJ18T6zdDMCsaEgxmw=";
  };

  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 honk-core "$out/bin/honk-core"
    install -Dm644 LICENSE "$out/share/licenses/honk/LICENSE"
    cp -r doona doona-lite "$out/share/licenses/honk/"
    install -Dm644 README.md "$out/share/doc/honk/README.md"
    printf '%s\n' \
      'honk and its build scripts: https://github.com/daeuniverse/honk/tree/v${version}' \
      'Embedded doona and doona lite: https://github.com/Zakkaus/doona/tree/v0.1.0-rc.7' \
      > "$out/share/doc/honk/SOURCE"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/honk-core" --version)" = "honk-core v${version}"
    runHook postInstallCheck
  '';

  meta = {
    description = "Linux transparent proxy with eBPF routing and the embedded doona dashboard";
    homepage = "https://github.com/daeuniverse/honk";
    changelog = "https://github.com/daeuniverse/honk/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "honk-core";
  };
}

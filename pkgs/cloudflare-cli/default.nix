{ lib
, stdenvNoCC
, fetchurl
, makeWrapper
, nodejs_22
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cloudflare-cli";
  version = "1.1.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/cf/-/cf-${finalAttrs.version}.tgz";
    hash = "sha256-wYLtRZguI/UO6I8MdWArikDXdaa4R/K3xPBf543B4IE=";
  };

  nativeBuildInputs = [ makeWrapper ];

  sourceRoot = "package";
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/cf" "$out/bin"
    cp -r . "$out/lib/cf/"
    chmod +x "$out/lib/cf/bin/cf"

    makeWrapper "${nodejs_22}/bin/node" "$out/bin/cf" \
      --add-flags "$out/lib/cf/bin/cf"
    ln -s cf "$out/bin/cloudflare"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/cf" --version)" = "${finalAttrs.version}"
    test -L "$out/bin/cloudflare"
    runHook postInstallCheck
  '';

  meta = {
    description = "Cloudflare's unified command-line interface for the Cloudflare platform";
    homepage = "https://developers.cloudflare.com/changelog/post/2026-12-08-general-availability/";
    license = with lib.licenses; [ mit asl20 ];
    platforms = lib.platforms.linux;
    mainProgram = "cf";
  };
})

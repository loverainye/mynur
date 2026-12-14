{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  gcc,
  makeWrapper,
  upx,
  alsa-lib,
  fontconfig,
  freetype,
  libGL,
  libX11,
  libXcursor,
  libXi,
  libXrandr,
  libXrender,
  libxcb,
  libxkbcommon,
  wayland,
  wayland-protocols,
  xcbutil,
  xcbutilcursor,
  xcbutilimage,
  xcbutilkeysyms,
  xcbutilrenderutil,
  xcbutilwm,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rustgrid";
  version = "0.1.24";

  src = fetchurl {
    url = "https://github.com/yisier/rustgrid/releases/download/v${finalAttrs.version}/RustGrid-${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-aZ+3PXAB0vzX0IwsnQdw1RI6/vCKMNiq1/BZsZjBkys=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    upx
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    gcc.cc.lib
    libGL
    libX11
    libXcursor
    libXi
    libXrandr
    libXrender
    libxcb
    libxkbcommon
    wayland
    wayland-protocols
    xcbutil
    xcbutilcursor
    xcbutilimage
    xcbutilkeysyms
    xcbutilrenderutil
    xcbutilwm
    zlib
  ];

  unpackPhase = ''
    runHook preUnpack
    tar -xzf "$src"
    upx -d RustGrid
    runHook postUnpack
  '';

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 RustGrid "$out/bin/rustgrid"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/rustgrid" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}"
  '';

  meta = {
    description = "Lightweight native SQL, Redis and MongoDB database tool";
    homepage = "https://github.com/yisier/rustgrid";
    changelog = "https://github.com/yisier/rustgrid/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "rustgrid";
  };
})

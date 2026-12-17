{ xwayland-satellite }:

xwayland-satellite.overrideAttrs (oldAttrs: {
  patches = (oldAttrs.patches or [ ]) ++ [ ./patches/558-non-input-utility-popups.patch ];

  # Run window-role unit tests without starting a Wayland compositor.
  doCheck = true;
  cargoTestFlags = [
    "--lib"
    "xstate::tests::window_role_heuristics"
  ];
})

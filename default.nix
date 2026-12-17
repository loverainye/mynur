{ pkgs ? import <nixpkgs> { } }:

{
  kiri = pkgs.callPackage ./pkgs/kiri { };
  codex = pkgs.callPackage ./pkgs/codex { };
  chatgpt = pkgs.callPackage ./pkgs/chatgpt { };
  claude-code = pkgs.callPackage ./pkgs/claude-code { };
  opencode-cli = pkgs.callPackage ./pkgs/opencode-cli { };
  opencode-gui = pkgs.callPackage ./pkgs/opencode-gui { };
  mimode-cli = pkgs.callPackage ./pkgs/mimode-cli { };
  antigravity = pkgs.callPackage ./pkgs/antigravity { };
  antigravity-cli = pkgs.callPackage ./pkgs/antigravity-cli { };
  qoder = pkgs.callPackage ./pkgs/qoder { };
  qoder-cli = pkgs.callPackage ./pkgs/qoder-cli { };
  workbuddy = pkgs.callPackage ./pkgs/workbuddy { };
  cc-switch-cli = pkgs.callPackage ./pkgs/cc-switch-cli { };
  cc-switch-gui = pkgs.callPackage ./pkgs/cc-switch-gui { };
  cctui = pkgs.callPackage ./pkgs/cctui { };
  kilo-cli = pkgs.callPackage ./pkgs/kilo-cli { };
  oh-my-opencode = pkgs.callPackage ./pkgs/oh-my-opencode { };
  opencode-bridge = pkgs.callPackage ./pkgs/opencode-bridge { };
  graphify = pkgs.callPackage ./pkgs/graphify { };
  dingtalk = pkgs.callPackage ./pkgs/dingtalk { };
  xwayland-satellite = pkgs.callPackage ./pkgs/xwayland-satellite { };
  duckdb-odbc = pkgs.callPackage ./pkgs/duckdb-odbc { };
  warpd = pkgs.callPackage ./pkgs/warpd { };
  rustdesk = pkgs.callPackage ./pkgs/rustdesk { };
  v2rayn = pkgs.callPackage ./pkgs/v2rayn { };
  daed = pkgs.callPackage ./pkgs/daed { };
  honk = pkgs.callPackage ./pkgs/honk { };
  cloudflare-cli = pkgs.callPackage ./pkgs/cloudflare-cli { };
  xdg-desktop-portal-generic = pkgs.callPackage ./pkgs/xdg-desktop-portal-generic { };
  qwen-code = pkgs.callPackage ./pkgs/qwen-code { };
  fcitx5-vinput = pkgs.callPackage ./pkgs/fcitx5-vinput { };
  wechatpay-dev-cli = pkgs.callPackage ./pkgs/wechatpay-dev-cli { };
  rustgrid = pkgs.callPackage ./pkgs/rustgrid { };
  intellij-idea = pkgs.callPackage ./pkgs/intellij-idea { };
  univpn = pkgs.callPackage ./pkgs/univpn { };
  openunivpn = pkgs.callPackage ./pkgs/openunivpn { };
}

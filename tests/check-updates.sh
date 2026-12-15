#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

codex_fixture_version="rust-v0.150.1"
codex_update_version="rust-v0.151.0"
export MOCK_CODEX_VERSION="$codex_fixture_version"
cc_switch_gui_fixture_version="3.20.4"
cc_switch_gui_update_version="4.0.22"
cc_switch_gui_fixture_hash="sha256-5TDzWxKePeNNqkvpoG5YdkLljQpodPdVkT000BQmd/I="
cc_switch_gui_update_hash="sha256-7wJhvZ6E17ebA5P8xdvJFmSrG3cdIv0Qjbya2g97P8c="
workbuddy_fixture_version="5.5.3.37748631"
workbuddy_fixture_url="https://download.codebuddy.cn/workbuddy/saas/linux-x64-deb/WorkBuddy-linux-x64-deb-${workbuddy_fixture_version}-104760a2.deb"
workbuddy_fixture_hash="sha256-xdtfJpVhgiybCsFokec7kAVtrEoTQ2lwADberpJ3sGI="
workbuddy_update_version="5.5.4.12345678"
workbuddy_update_url="https://download.codebuddy.cn/workbuddy/saas/linux-x64-deb/WorkBuddy-linux-x64-deb-${workbuddy_update_version}-abcdef12.deb"
intellij_idea_fixture_version="2026.3"
intellij_idea_update_version="2026.3.1"

current_cc_switch_gui_version=$(grep -oP 'version\s*=\s*"\K[^"]+' \
  "$repo_root/pkgs/cc-switch-gui/default.nix")
export MOCK_CC_SWITCH_GUI_VERSION="v$current_cc_switch_gui_version"
export MOCK_WORKBUDDY_METADATA="{\"version\":\"$workbuddy_fixture_version\",\"url\":\"$workbuddy_fixture_url\",\"sha256hash\":\"f645111736fecccdcd8aedd36248f65dd48e10bad40f9788651487e4da262329\"}"

mkdir -p "$tmp_dir/bin"
{
printf '#!%s\n' "$(command -v bash)"
cat <<'EOF'
set -euo pipefail
repo=""
while [ "$#" -gt 0 ]; do
  if [ "$1" = "--repo" ]; then
    repo="$2"
    break
  fi
  shift
done
if [ "${MOCK_FAIL_REPO:-}" = "$repo" ]; then
  exit 0
fi
case "$repo" in
  openai/codex) printf '%s\n' "$MOCK_CODEX_VERSION" ;;
  anthropics/claude-code) printf '%s\n' v2.1.235 ;;
  anomalyco/opencode) printf '%s\n' v1.18.17 ;;
  XiaomiMiMo/MiMo-Code) printf '%s\n' v0.1.12 ;;
  google-antigravity/antigravity-cli) printf '%s\n' 1.1.14 ;;
  SaladDay/cc-switch-cli) printf '%s\n' v5.10.2 ;;
  farion1231/cc-switch) printf '%s\n' "$MOCK_CC_SWITCH_GUI_VERSION" ;;
  Kilo-Org/kilocode) printf '%s\n' jetbrains/v7.0.16 v7.4.22 ;;
  code-yeongyu/oh-my-openagent) printf '%s\n' "${MOCK_OH_MY_VERSION:-v5.0.0-beta.10}" ;;
  rustdesk/rustdesk) printf '%s\n' 1.4.9 ;;
esac
EOF
} > "$tmp_dir/bin/gh"
chmod +x "$tmp_dir/bin/gh"
{
printf '#!%s\n' "$(command -v bash)"
cat <<'EOF'
set -euo pipefail
url=""
for argument in "$@"; do
  url="$argument"
done
case "$url" in
  'https://api.github.com/repos/farion1231/cc-switch/releases?per_page=100')
    printf '%s\n' "${MOCK_CC_SWITCH_GUI_RELEASES:-[]}"
    ;;
  *copilot.tencent.com/v2/update?platform=workbuddy-linux-x64-deb)
    printf '%s\n' "$MOCK_WORKBUDDY_METADATA"
    ;;
  'https://data.services.jetbrains.com/products/releases?code=IIU&latest=true&type=release')
    version="${MOCK_INTELLIJ_IDEA_VERSION:-2026.3}"
    asset="https://download.jetbrains.com/idea/idea-$version.tar.gz"
    printf '{"IIU":[{"version":"%s","build":"%s","type":"release","downloads":{"linux":{"link":"%s","checksumLink":"%s.sha256"}}}]}\n' \
      "$version" "${MOCK_INTELLIJ_IDEA_BUILD:-263.7307.200}" "$asset" "$asset"
    ;;
  https://download.jetbrains.com/idea/idea-*.tar.gz.sha256)
    filename="${url##*/}"
    printf '%s *%s\n' \
      "${MOCK_INTELLIJ_IDEA_CHECKSUM:-4c7d26bd9241e188f6a419c22d22ce08510fd0a769489573626987bed15ea4f5}" \
      "${filename%.sha256}"
    ;;
  *)
    printf '[]\n'
    ;;
esac
EOF
} > "$tmp_dir/bin/curl"
chmod +x "$tmp_dir/bin/curl"
{
printf '#!%s\n' "$(command -v bash)"
cat <<'EOF'
set -euo pipefail
if [ "${1:-}" = "store" ] && [ "${2:-}" = "prefetch-file" ]; then
  url="$4"
  if [[ "$url" == *download.codebuddy.cn/workbuddy/* ]]; then
    hash="${MOCK_WORKBUDDY_PREFETCH_HASH:-sha256-xdtfJpVhgiybCsFokec7kAVtrEoTQ2lwADberpJ3sGI=}"
  elif [[ "$url" == *farion1231/cc-switch/*Linux-x86_64.deb ]]; then
    if [ "${MOCK_CC_SWITCH_GUI_PREFETCH_FAIL:-false}" = true ]; then
      exit 1
    fi
    if [ -n "${MOCK_CC_SWITCH_GUI_EXPECTED_URL:-}" ] \
      && [ "$url" != "$MOCK_CC_SWITCH_GUI_EXPECTED_URL" ]; then
      echo "unexpected cc-switch-gui URL: $url" >&2
      exit 1
    fi
    hash="${MOCK_CC_SWITCH_GUI_PREFETCH_HASH:-sha256-7wJhvZ6E17ebA5P8xdvJFmSrG3cdIv0Qjbya2g97P8c=}"
  else
    hash="${MOCK_CODEX_PREFETCH_HASH:-sha256-ERERERERERERERERERERERERERERERERERERERERERE=}"
  fi
  printf '{"hash":"%s","storePath":"/nix/store/mock-package"}\n' "$hash"
  exit 0
fi
exit 1
EOF
} > "$tmp_dir/bin/nix"
chmod +x "$tmp_dir/bin/nix"

codex_checksums="$repo_root/tests/fixtures/codex-package_SHA256SUMS"
workbuddy_metadata="$tmp_dir/workbuddy-update.json"
printf '%s\n' "$MOCK_WORKBUDDY_METADATA" > "$workbuddy_metadata"
export WORKBUDDY_METADATA_FILE="$workbuddy_metadata"

# Codex 包会被定时 workflow 自动更新，测试必须使用固定版本作为基线。
codex_fixture_root="$tmp_dir/codex-fixture"
mkdir -p "$codex_fixture_root"
cp -r "$repo_root/pkgs" "$codex_fixture_root/"
chmod -R u+rwX "$codex_fixture_root/pkgs"
sed -i \
  -e "s/version = \"rust-v[^\"]*\"/version = \"$codex_fixture_version\"/" \
  -e 's/hash = "[^"]*"/hash = "sha256-AKunBPAp9twNlIvkB6dW4Ml8yEATL9aRNTssawpQWxc="/' \
  "$codex_fixture_root/pkgs/codex/default.nix"
sed -i \
  -e "s/version = \"[^\"]*\"/version = \"$workbuddy_fixture_version\"/" \
  -e "s#url = \"[^\"]*\"#url = \"$workbuddy_fixture_url\"#" \
  -e "s#hash = \"sha256-[^\"]*\"#hash = \"$workbuddy_fixture_hash\"#" \
  "$codex_fixture_root/pkgs/workbuddy/default.nix"
sed -i \
  -e "s/version = \"[^\"]*\"/version = \"$intellij_idea_fixture_version\"/" \
  -e 's/buildNumber = "[^"]*"/buildNumber = "263.7307.200"/' \
  -e 's#hash = "sha256-[^"]*"#hash = "sha256-alP/cfSgat1Ml+3E7+hsgxGf+C5bXp8dti/JWZW9ayU="#' \
  "$codex_fixture_root/pkgs/intellij-idea/default.nix"

output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  MOCK_CODEX_VERSION="$codex_fixture_version" \
  CODEX_CHECKSUMS_FILE="$codex_checksums" \
  CHATGPT_PACKAGES_FILE="$repo_root/tests/fixtures/chatgpt-Packages" \
  bash "$repo_root/scripts/check-updates.sh")

grep -q '^CHECK_UPDATES_FAILED=false$' <<< "$output"
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=false$' <<< "$output"
grep -Fq "✅ codex: $codex_fixture_version (版本与 hash 均为最新)" <<< "$output"
grep -q '^🔄 kilo-cli: .* → 7.4.22$' <<< "$output"
grep -q '^🔄 oh-my-opencode: .* → 5.0.0-beta.10$' <<< "$output"
grep -q '^✅ opencode-cli: 1.18.18 (高于上游 1.18.17)$' <<< "$output"
grep -Fq "✅ cc-switch-gui: $current_cc_switch_gui_version (已是最新)" <<< "$output"
grep -Fq "✅ workbuddy: $workbuddy_fixture_version (已是最新)" <<< "$output"
grep -Fq "✅ intellij-idea: $intellij_idea_fixture_version (已是最新)" <<< "$output"
if grep -q '^🔄 opencode-cli:' <<< "$output"; then
  echo "不应把较旧的上游版本当作更新" >&2
  exit 1
fi
if grep -q 'antigravity: 无法获取' <<< "$output"; then
  echo "不支持 GitHub Release 的 antigravity 不应参与通用检查" >&2
  exit 1
fi

stable_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  MOCK_OH_MY_VERSION=v5.0.0 \
  CODEX_CHECKSUMS_FILE="$codex_checksums" \
  CHATGPT_PACKAGES_FILE="$repo_root/tests/fixtures/chatgpt-Packages" \
  bash "$repo_root/scripts/check-updates.sh")
grep -q '^🔄 oh-my-opencode: 5.0.0-beta.7 → 5.0.0$' <<< "$stable_output"

set +e
failure_output=$(PATH="$tmp_dir/bin:$PATH" \
  MOCK_FAIL_REPO=openai/codex \
  MOCK_CODEX_VERSION="$codex_fixture_version" \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  CODEX_CHECKSUMS_FILE="$codex_checksums" \
  CHATGPT_PACKAGES_FILE="$repo_root/tests/fixtures/chatgpt-Packages" \
  bash "$repo_root/scripts/check-updates.sh" 2>&1)
failure_status=$?
set -e
if [ "$failure_status" -eq 0 ]; then
  echo "上游查询失败时脚本应返回非零状态" >&2
  exit 1
fi
grep -q '^CHECK_UPDATES_FAILED=true$' <<< "$failure_output"
grep -q '^CHECK_UPDATES_FAILURES=codex: 无法获取匹配前缀 rust-v0\. 的最新版本;' <<< "$failure_output"

codex_only_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=codex \
  MOCK_CODEX_VERSION="$codex_fixture_version" \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  CODEX_CHECKSUMS_FILE="$codex_checksums" \
  bash "$repo_root/scripts/check-updates.sh")
grep -q '^✅ codex:' <<< "$codex_only_output"
if grep -Eq '^(✅|🔄|⚠️) (chatgpt|claude-code):' <<< "$codex_only_output"; then
  echo "CHECK_UPDATES_ONLY=codex 不应检查其他包" >&2
  exit 1
fi

workbuddy_only_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=workbuddy \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  bash "$repo_root/scripts/check-updates.sh")
grep -Fq "✅ workbuddy: $workbuddy_fixture_version (已是最新)" \
  <<< "$workbuddy_only_output"
if grep -Eq '^(✅|🔄|⚠️) (codex|chatgpt|claude-code):' <<< "$workbuddy_only_output"; then
  echo "CHECK_UPDATES_ONLY=workbuddy 不应检查其他包" >&2
  exit 1
fi
workbuddy_curl_output=$(env -u WORKBUDDY_METADATA_FILE \
  PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=workbuddy \
  CHECK_UPDATES_REPO_ROOT="$codex_fixture_root" \
  bash "$repo_root/scripts/check-updates.sh")
grep -Fq "✅ workbuddy: $workbuddy_fixture_version (已是最新)" \
  <<< "$workbuddy_curl_output"

cc_switch_gui_root="$tmp_dir/cc-switch-gui-root"
mkdir -p "$cc_switch_gui_root/pkgs/cc-switch-gui"
cp "$repo_root/pkgs/cc-switch-gui/default.nix" \
  "$cc_switch_gui_root/pkgs/cc-switch-gui/default.nix"
sed -i \
  -e "s/version = \"[^\"]*\"/version = \"$cc_switch_gui_fixture_version\"/" \
  -e "s#hash = \"sha256-[^\"]*\"#hash = \"$cc_switch_gui_fixture_hash\"#" \
  "$cc_switch_gui_root/pkgs/cc-switch-gui/default.nix"
cp "$cc_switch_gui_root/pkgs/cc-switch-gui/default.nix" \
  "$tmp_dir/cc-switch-gui-before.nix"
cc_switch_gui_url="https://github.com/farion1231/cc-switch/releases/download/v${cc_switch_gui_update_version}/CC-Switch-v${cc_switch_gui_update_version}-Linux-x86_64.deb"
cc_switch_gui_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=cc-switch-gui \
  CHECK_UPDATES_REPO_ROOT="$cc_switch_gui_root" \
  MOCK_CC_SWITCH_GUI_VERSION="v$cc_switch_gui_update_version" \
  MOCK_CC_SWITCH_GUI_EXPECTED_URL="$cc_switch_gui_url" \
  MOCK_CC_SWITCH_GUI_PREFETCH_HASH="$cc_switch_gui_update_hash" \
  bash "$repo_root/scripts/check-updates.sh" --apply)
grep -Fq "🔄 cc-switch-gui: $cc_switch_gui_fixture_version → $cc_switch_gui_update_version" \
  <<< "$cc_switch_gui_output"
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=true$' <<< "$cc_switch_gui_output"
grep -Fq "📝 cc-switch-gui: $cc_switch_gui_fixture_version → $cc_switch_gui_update_version (版本与 hash 已同步更新)" \
  <<< "$cc_switch_gui_output"
grep -Fq "version = \"$cc_switch_gui_update_version\"" \
  "$cc_switch_gui_root/pkgs/cc-switch-gui/default.nix"
grep -Fq "hash = \"$cc_switch_gui_update_hash\"" \
  "$cc_switch_gui_root/pkgs/cc-switch-gui/default.nix"

# 后续主版本也应被识别，避免仅把 3.x 的限制改成 4.x。
cc_switch_gui_future_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=cc-switch-gui \
  CHECK_UPDATES_REPO_ROOT="$cc_switch_gui_root" \
  MOCK_CC_SWITCH_GUI_VERSION=v5.0.0 \
  bash "$repo_root/scripts/check-updates.sh")
grep -Fq "🔄 cc-switch-gui: $cc_switch_gui_update_version → 5.0.0" \
  <<< "$cc_switch_gui_future_output"
grep -q '^CHECK_UPDATES_FAILED=false$' <<< "$cc_switch_gui_future_output"

# gh 无结果时，API 回退仍需跨主版本，并排除草稿和预发布版本。
cc_switch_gui_releases='[
  {"tag_name":"v7.0.0","draft":true,"prerelease":false},
  {"tag_name":"v6.0.0-beta.1","draft":false,"prerelease":true},
  {"tag_name":"v5.0.0","draft":false,"prerelease":false},
  {"tag_name":"v3.20.4","draft":false,"prerelease":false}
]'
cc_switch_gui_curl_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=cc-switch-gui \
  CHECK_UPDATES_REPO_ROOT="$cc_switch_gui_root" \
  MOCK_FAIL_REPO=farion1231/cc-switch \
  MOCK_CC_SWITCH_GUI_RELEASES="$cc_switch_gui_releases" \
  bash "$repo_root/scripts/check-updates.sh")
grep -Fq "🔄 cc-switch-gui: $cc_switch_gui_update_version → 5.0.0" \
  <<< "$cc_switch_gui_curl_output"
grep -q '^CHECK_UPDATES_FAILED=false$' <<< "$cc_switch_gui_curl_output"

cc_switch_gui_failure_root="$tmp_dir/cc-switch-gui-failure-root"
mkdir -p "$cc_switch_gui_failure_root/pkgs/cc-switch-gui"
cp "$tmp_dir/cc-switch-gui-before.nix" \
  "$cc_switch_gui_failure_root/pkgs/cc-switch-gui/default.nix"
set +e
cc_switch_gui_failure_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=cc-switch-gui \
  CHECK_UPDATES_REPO_ROOT="$cc_switch_gui_failure_root" \
  MOCK_CC_SWITCH_GUI_VERSION="v$cc_switch_gui_update_version" \
  MOCK_CC_SWITCH_GUI_PREFETCH_HASH=sha256-invalid \
  bash "$repo_root/scripts/check-updates.sh" --apply 2>&1)
cc_switch_gui_failure_status=$?
set -e
if [ "$cc_switch_gui_failure_status" -eq 0 ]; then
  echo "cc-switch-gui 预取结果无效时脚本应返回非零状态" >&2
  exit 1
fi
grep -q '^CHECK_UPDATES_FAILURES=cc-switch-gui: deb 预取结果格式无效;' \
  <<< "$cc_switch_gui_failure_output"
cmp "$tmp_dir/cc-switch-gui-before.nix" \
  "$cc_switch_gui_failure_root/pkgs/cc-switch-gui/default.nix"

update_checksums="$tmp_dir/codex-update-SHA256SUMS"
printf '%s  %s\n' \
  '1111111111111111111111111111111111111111111111111111111111111111' \
  'codex-package-x86_64-unknown-linux-musl.tar.gz' > "$update_checksums"
apply_root="$tmp_dir/apply-root"
mkdir -p "$apply_root/pkgs/codex"
cp "$codex_fixture_root/pkgs/codex/default.nix" "$apply_root/pkgs/codex/default.nix"
apply_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=codex \
  CHECK_UPDATES_REPO_ROOT="$apply_root" \
  CODEX_CHECKSUMS_FILE="$update_checksums" \
  MOCK_CODEX_VERSION="$codex_update_version" \
  bash "$repo_root/scripts/check-updates.sh" --apply)
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=true$' <<< "$apply_output"
grep -Fq "version = \"$codex_update_version\"" "$apply_root/pkgs/codex/default.nix"
grep -q 'hash = "sha256-ERERERERERERERERERERERERERERERERERERERERERE="' \
  "$apply_root/pkgs/codex/default.nix"
grep -Fq "version = \"$codex_fixture_version\"" "$codex_fixture_root/pkgs/codex/default.nix"

atomic_packages="$tmp_dir/chatgpt-atomic-Packages"
printf '%s\n' \
  'Package: chatgpt' \
  'Version: 99.0.0' \
  'Architecture: amd64' \
  'SHA256: 2222222222222222222222222222222222222222222222222222222222222222' \
  > "$atomic_packages"
atomic_root="$tmp_dir/atomic-root"
mkdir -p "$atomic_root/pkgs/codex" "$atomic_root/pkgs/chatgpt"
cp "$codex_fixture_root/pkgs/codex/default.nix" "$atomic_root/pkgs/codex/default.nix"
cp "$repo_root/pkgs/chatgpt/default.nix" "$atomic_root/pkgs/chatgpt/default.nix"
sed -i 's/^    hash = /    sha256 = /' "$atomic_root/pkgs/chatgpt/default.nix"
cp "$atomic_root/pkgs/codex/default.nix" "$tmp_dir/atomic-codex-before.nix"
cp "$atomic_root/pkgs/chatgpt/default.nix" "$tmp_dir/atomic-chatgpt-before.nix"
set +e
atomic_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_REPO_ROOT="$atomic_root" \
  CODEX_CHECKSUMS_FILE="$update_checksums" \
  CHATGPT_PACKAGES_FILE="$atomic_packages" \
  MOCK_CODEX_VERSION="$codex_update_version" \
  bash "$repo_root/scripts/check-updates.sh" --apply 2>&1)
atomic_status=$?
set -e
if [ "$atomic_status" -eq 0 ]; then
  echo "批量更新中任一文件无效时脚本应返回非零状态" >&2
  exit 1
fi
grep -q 'chatgpt/default.nix: 版本或 hash 字段不是唯一可替换项' <<< "$atomic_output"
cmp "$tmp_dir/atomic-codex-before.nix" "$atomic_root/pkgs/codex/default.nix"
cmp "$tmp_dir/atomic-chatgpt-before.nix" "$atomic_root/pkgs/chatgpt/default.nix"
if find "$atomic_root/pkgs" -name '.default.nix.*' -print -quit | grep -q .; then
  echo "批量更新失败后不应残留临时文件" >&2
  exit 1
fi

wrong_hash_root="$tmp_dir/wrong-hash-root"
mkdir -p "$wrong_hash_root/pkgs/codex"
cp "$codex_fixture_root/pkgs/codex/default.nix" "$wrong_hash_root/pkgs/codex/default.nix"
sed -i \
  's#sha256-AKunBPAp9twNlIvkB6dW4Ml8yEATL9aRNTssawpQWxc=#sha256-ERERERERERERERERERERERERERERERERERERERERERE=#' \
  "$wrong_hash_root/pkgs/codex/default.nix"
wrong_hash_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=codex \
  CHECK_UPDATES_REPO_ROOT="$wrong_hash_root" \
  CODEX_CHECKSUMS_FILE="$codex_checksums" \
  bash "$repo_root/scripts/check-updates.sh")
grep -Fq "🔄 codex: $codex_fixture_version (hash 需要修正)" <<< "$wrong_hash_output"
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=true$' <<< "$wrong_hash_output"

invalid_checksums="$tmp_dir/codex-invalid-SHA256SUMS"
printf '%s\n' 'invalid checksum manifest' > "$invalid_checksums"
set +e
invalid_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=codex \
  CODEX_CHECKSUMS_FILE="$invalid_checksums" \
  bash "$repo_root/scripts/check-updates.sh" 2>&1)
invalid_status=$?
set -e
if [ "$invalid_status" -eq 0 ]; then
  echo "Codex 校验清单无效时脚本应返回非零状态" >&2
  exit 1
fi
grep -Fq "CHECK_UPDATES_FAILURES=codex: $codex_fixture_version 的校验清单格式无效;" \
  <<< "$invalid_output"

prefetch_root="$tmp_dir/prefetch-root"
mkdir -p "$prefetch_root/pkgs/codex"
cp "$codex_fixture_root/pkgs/codex/default.nix" "$prefetch_root/pkgs/codex/default.nix"
cp "$prefetch_root/pkgs/codex/default.nix" "$tmp_dir/prefetch-before.nix"
set +e
prefetch_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=codex \
  CHECK_UPDATES_REPO_ROOT="$prefetch_root" \
  CODEX_CHECKSUMS_FILE="$update_checksums" \
  MOCK_CODEX_VERSION="$codex_update_version" \
  MOCK_CODEX_PREFETCH_HASH=sha256-mismatch \
  bash "$repo_root/scripts/check-updates.sh" --apply 2>&1)
prefetch_status=$?
set -e
if [ "$prefetch_status" -eq 0 ]; then
  echo "组合包实际 hash 不匹配时脚本应返回非零状态" >&2
  exit 1
fi
grep -q '^CHECK_UPDATES_FAILURES=codex: 组合包实际 hash 与校验清单不一致;' <<< "$prefetch_output"
cmp "$tmp_dir/prefetch-before.nix" "$prefetch_root/pkgs/codex/default.nix"

workbuddy_update_metadata="$tmp_dir/workbuddy-new.json"
printf '%s\n' \
  "{\"version\":\"$workbuddy_update_version\",\"url\":\"$workbuddy_update_url\",\"sha256hash\":\"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\"}" \
  > "$workbuddy_update_metadata"
workbuddy_apply_root="$tmp_dir/workbuddy-apply-root"
mkdir -p "$workbuddy_apply_root/pkgs/workbuddy"
cp "$codex_fixture_root/pkgs/workbuddy/default.nix" "$workbuddy_apply_root/pkgs/workbuddy/default.nix"
cp "$workbuddy_apply_root/pkgs/workbuddy/default.nix" "$tmp_dir/workbuddy-before.nix"
workbuddy_apply_output=$(PATH="$tmp_dir/bin:$PATH" \
  CHECK_UPDATES_ONLY=workbuddy \
  CHECK_UPDATES_REPO_ROOT="$workbuddy_apply_root" \
  WORKBUDDY_METADATA_FILE="$workbuddy_update_metadata" \
  MOCK_WORKBUDDY_PREFETCH_HASH="$workbuddy_fixture_hash" \
  bash "$repo_root/scripts/check-updates.sh" --apply)
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=true$' <<< "$workbuddy_apply_output"
grep -q '^⚠️  workbuddy: 接口 hash 与 CDN 实际 hash 不一致，应用实际 hash$' <<< "$workbuddy_apply_output"
grep -Fq "version = \"$workbuddy_update_version\"" \
  "$workbuddy_apply_root/pkgs/workbuddy/default.nix"
grep -Fq "url = \"$workbuddy_update_url\"" \
  "$workbuddy_apply_root/pkgs/workbuddy/default.nix"
grep -Fq "hash = \"$workbuddy_fixture_hash\"" \
  "$workbuddy_apply_root/pkgs/workbuddy/default.nix"
cmp "$tmp_dir/workbuddy-before.nix" "$codex_fixture_root/pkgs/workbuddy/default.nix"

intellij_idea_root="$tmp_dir/intellij-idea"
mkdir -p "$intellij_idea_root/pkgs/intellij-idea"
intellij_idea_file="$intellij_idea_root/pkgs/intellij-idea/default.nix"
cp "$codex_fixture_root/pkgs/intellij-idea/default.nix" "$intellij_idea_file"
check_intellij_idea() {
  PATH="$tmp_dir/bin:$PATH" \
    CHECK_UPDATES_ONLY=intellij-idea \
    CHECK_UPDATES_REPO_ROOT="$intellij_idea_root" \
    MOCK_INTELLIJ_IDEA_VERSION="$intellij_idea_update_version" \
    MOCK_INTELLIJ_IDEA_BUILD="263.8311.190" \
    bash "$repo_root/scripts/check-updates.sh" "$@"
}

if output=$(MOCK_INTELLIJ_IDEA_CHECKSUM=invalid check_intellij_idea --apply 2>&1); then
  echo "IntelliJ IDEA 校验值无效时，更新应失败" >&2
  exit 1
fi
grep -q '^CHECK_UPDATES_FAILURES=intellij-idea: 官方 SHA-256 校验值无效;' <<< "$output"
cmp "$codex_fixture_root/pkgs/intellij-idea/default.nix" "$intellij_idea_file"

output=$(check_intellij_idea --apply)
grep -Fq "intellij-idea: $intellij_idea_fixture_version → $intellij_idea_update_version" <<< "$output"
grep -q '^CHECK_UPDATES_HAS_APPLYABLE_UPDATES=true$' <<< "$output"
grep -Fq "version = \"$intellij_idea_update_version\";" "$intellij_idea_file"
grep -Fq 'buildNumber = "263.8311.190";' "$intellij_idea_file"
grep -Fq 'hash = "sha256-TH0mvZJB4Yj2pBnCLSLOCFEP0KdpSJVzYmmHvtFepPU=";' "$intellij_idea_file"

echo "check-updates tests passed"

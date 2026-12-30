#!/usr/bin/env bash
# ブラウザ版の GitHub Codespaces で、画面からローカルバックエンドを呼べるようにする。
#
# notes-app フォルダ（amplify.jsonc があるフォルダ）で実行する。
#   ../scripts/codespaces-setup.sh          amplify.jsonc の trustedOrigins にこの Codespace の画面の URL を入れる
#   ../scripts/codespaces-setup.sh check    local run の起動後に、画面からバックエンドに届くかを確認する
#
# 何度実行しても同じ結果になる。amplify.jsonc を書き換えたときやブランチを切り替えたときは、もう一度実行する。
set -euo pipefail

if [ ! -f amplify.jsonc ]; then
  echo "amplify.jsonc が見つかりません。notes-app フォルダに移動してから実行してください（例: cd notes-app）。" >&2
  exit 1
fi

if [ -z "${CODESPACE_NAME:-}" ] || [ -z "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
  echo "Codespaces の外で実行されています。手元の PC では、このスクリプトは不要です。" >&2
  exit 1
fi

frontend="https://${CODESPACE_NAME}-3000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
backend="https://${CODESPACE_NAME}-3001.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"

setup() {
  # amplify.jsonc はコメント付きの JSON なので、コメントを残したまま 1 行だけ足す
  FRONTEND="$frontend" node <<'EOF'
const fs = require('fs');
const file = 'amplify.jsonc';
const origin = process.env.FRONTEND;
let text = fs.readFileSync(file, 'utf8');

if (text.includes(origin)) {
  console.log(`変更なし: ${origin} は trustedOrigins に入っています`);
  process.exit(0);
}

const line = `"trustedOrigins": ["${origin}"], // Codespaces 用（codespaces-setup.sh が追加）`;

if (/"trustedOrigins"\s*:/.test(text)) {
  console.error('amplify.jsonc に別の trustedOrigins があります。次の URL を手で追加してください:');
  console.error(`  ${origin}`);
  process.exit(1);
} else if (/"auth"\s*:\s*\{/.test(text)) {
  text = text.replace(/("auth"\s*:\s*\{)(\s*\n(\s*))/, (_, head, gap, indent) => `${head}${gap}${line}\n${indent}`);
} else if (/"backend"\s*:\s*\{\s*\}/.test(text)) {
  // backend.auth を書くと既定値が丸ごと置き換わるので、メール/パスワードの有効化も書く
  text = text.replace(
    /"backend"\s*:\s*\{\s*\}/,
    `"backend": {\n    "auth": {\n      ${line}\n      "emailAndPassword": { "enabled": true }\n    }\n  }`,
  );
} else {
  console.error('amplify.jsonc の形が想定と違います。backend.auth の trustedOrigins に次の URL を手で追加してください:');
  console.error(`  ${origin}`);
  process.exit(1);
}

fs.writeFileSync(file, text);
console.log(`追加しました: trustedOrigins に ${origin}`);
EOF
  echo
  echo "次の手順:"
  echo "  1. aws amplifygen3 local run を起動し直す（起動中なら local stop してから）"
  echo "  2. ポートタブで 3001 番を右クリック →「ポートの表示範囲」→「Public」"
  echo "  3. ../scripts/codespaces-setup.sh check"
}

check() {
  local ok=true

  echo "--- 1. 3001 番（ローカルバックエンド）に外から届くか"
  local status
  status=$(curl -s -o /dev/null -w '%{http_code}' "$backend/auth/get-session" -H 'apikey: hpk_v1.local' || true)
  if [ "$status" = "200" ]; then
    echo "OK"
  else
    echo "NG（HTTP $status）"
    echo "  → local run が起動しているか、ポートタブで 3001 番が「Public」になっているかを確認してください"
    ok=false
  fi

  echo "--- 2. バックエンドが画面の URL を信頼しているか"
  if curl -si -X OPTIONS "$backend/auth/sign-in/email" \
      -H "Origin: $frontend" -H 'Access-Control-Request-Method: POST' \
      | grep -qi "access-control-allow-origin: $frontend"; then
    echo "OK"
  else
    echo "NG"
    echo "  → ../scripts/codespaces-setup.sh を実行してから、local run を起動し直してください"
    ok=false
  fi

  echo
  if [ "$ok" = true ]; then
    echo "準備できました。画面はこちら: $frontend"
  else
    exit 1
  fi
}

case "${1:-setup}" in
  setup) setup ;;
  check) check ;;
  *) echo "使い方: ../scripts/codespaces-setup.sh [check]（notes-app フォルダで実行）" >&2; exit 1 ;;
esac

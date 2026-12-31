#!/usr/bin/env bash
# 画面を通さずに Data API を呼ぶための JWT を取得して表示する（ローカルスタック用）。
#   使い方（notes-app フォルダで）: export TOKEN=$(../scripts/get-token.sh user1@example.com)
# パスワードは画面に表示されない入力欄で聞く。JWT の有効期限は 15 分。
set -euo pipefail

email="${1:?使い方: ../scripts/get-token.sh <email>（notes-app フォルダで実行）}"
api=$(aws amplifygen3 local status --output text --query data.endpoint)
key="hpk_v1.local"

read -r -s -p "パスワード ($email): " password
echo >&2

jar=$(mktemp)
trap 'rm -f "$jar"' EXIT

body=$(node -e 'console.log(JSON.stringify({ email: process.argv[1], password: process.argv[2] }))' "$email" "$password")
curl -sf -c "$jar" -X POST "$api/auth/sign-in/email" \
  -H "apikey: $key" -H 'content-type: application/json' -d "$body" > /dev/null \
  || { echo "サインインに失敗しました" >&2; exit 1; }

curl -sf -b "$jar" -H "apikey: $key" "$api/auth/token" \
  | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).token))'

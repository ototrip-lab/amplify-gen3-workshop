#!/usr/bin/env bash
# 指定したユーザーを承認者にする。
#   使い方（notes-app フォルダで）: ../scripts/add-approver.sh <email> [local|preview|production]
# ユーザーは先に作っておくこと（local: local backend user create / クラウド: backend user create）。
set -euo pipefail

email="${1:?使い方: ../scripts/add-approver.sh <email> [local|preview|production]（notes-app フォルダで実行）}"
target="${2:-local}"

if [ "$target" = "local" ]; then
  id=$(aws amplifygen3 local backend user get --email "$email" --query Id --output text)
else
  verified=$(aws amplifygen3 backend user get --env "$target" --email "$email" --query EmailVerified --output text)
  if [ "$verified" != "True" ] && [ "$verified" != "true" ]; then
    echo "メールアドレスが確認済みではないため中止します: $email" >&2
    exit 1
  fi
  id=$(aws amplifygen3 backend user get --env "$target" --email "$email" --query Id --output text)
fi

# SQL に埋め込む前に、ユーザー ID が英数字と - _ だけであることを確かめる
if ! [[ "$id" =~ ^[A-Za-z0-9_-]+$ ]]; then
  echo "想定外のユーザー ID です: $id" >&2
  exit 1
fi

sql="insert into public.approvers (user_id) values ('$id') on conflict (user_id) do nothing"
if [ "$target" = "local" ]; then
  aws amplifygen3 local db query "$sql" > /dev/null
else
  aws amplifygen3 db query "$sql" --env "$target" > /dev/null
fi
echo "承認者にしました: $email ($target)"

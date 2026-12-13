#!/bin/sh
# data/ を GitHub と揃える。どの AI から呼んでも同じことをする。
#   sh sync.sh pull   会話の初めに
#   sh sync.sh push   返事を終えたら
# data/ がリポジトリでなければ何もしない。

cd "$(dirname "$0")/data" 2>/dev/null || exit 0
[ -d .git ] && git remote get-url origin >/dev/null 2>&1 || exit 0

pull() {
  git pull -q --no-rebase --no-edit && return 0
  git merge --abort 2>/dev/null
  echo "data/ を GitHub と揃えようとして、ぶつかりました。執事に直すよう頼んでください" >&2
  exit 1
}

case "$1" in
  pull)
    pull
    ;;
  push)
    if [ -n "$(git status --porcelain)" ]; then
      git add -A && git commit -qm "書き足しを残す" || exit 0
    fi
    [ -n "$(git log origin/main..HEAD --oneline 2>/dev/null)" ] || exit 0
    pull
    git push -q
    ;;
  *)
    echo "使い方: sh sync.sh pull | push" >&2
    exit 2
    ;;
esac

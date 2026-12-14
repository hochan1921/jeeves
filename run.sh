#!/bin/sh
# 裏で執事を呼ぶ。深堀りのボタン（server.py）と、毎朝の定期タスクが使う。
#   sh run.sh news       data/news/ を今日の分に書き換える
#   sh run.sh deepdive   data/深堀り.md の作業中の件を書き換える
# 呼ぶ AI を替えるときは、一番下の claude の行だけを直す。
# 外の記事を読ませるので、書ける場所は必ずその仕事のファイルに絞る。

cd "$(dirname "$0")" || exit 1

case "$1" in
  news)
    ask="news スキルを呼び出して、data/news/ を今日の分に書き換える"
    write="./data/news/**"
    ;;
  deepdive)
    # 頼むのは決まった一文だけ。作業中の件の中身は執事がファイルから読む
    ask="deepdive スキルを呼び出して、data/深堀り.md の作業中の件を書き換える"
    write="./data/深堀り.md"
    ;;
  *)
    echo "使い方: sh run.sh news | deepdive" >&2
    exit 2
    ;;
esac

exec claude -p "$ask" --model sonnet --effort medium \
  --allowedTools "Skill($1)" Read Glob WebFetch WebSearch "Edit($write)" \
  "Bash(python3 -I .agents/skills/deepdive/resolve.py *)"

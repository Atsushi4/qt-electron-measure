#!/bin/sh
# コンテナの中で実行する。アプリを順に起動し、最初の描画までの時間と、
# 描画から 5 秒後のメモリ使用量（アプリの全プロセスの PSS の合計）を測る。
#   使い方: ./run.sh ./measure.sh [回数]
# 出力: アプリ名 回 起動時間(ms) PSS(kB) RSS(kB) プロセス数。回 0 は慣らし運転。
set -eu
here=$(cd "$(dirname "$0")" && pwd)
runs=${1:-5}
electron_dir=/opt/electron/node_modules/electron/dist

export DISPLAY=:99
Xvfb :99 -screen 0 1280x800x24 >/dev/null 2>&1 &
xvfb_pid=$!
trap 'kill $xvfb_pid 2>/dev/null || true' EXIT
sleep 1

# 実行ファイルが $1 の下にあるプロセスの PID を並べる
app_pids() {
    for p in /proc/[0-9]*; do
        exe=$(readlink "$p/exe" 2>/dev/null) || continue
        case $exe in "$1"/*) echo "${p#/proc/}" ;; esac
    done
}

sum_field() {
    field=$1; shift
    total=0
    for pid in "$@"; do
        v=$(awk -v f="$field:" '$1 == f { print $2 }' "/proc/$pid/smaps_rollup" 2>/dev/null) || v=0
        total=$((total + ${v:-0}))
    done
    echo "$total"
}

measure() {
    name=$1; exe_dir=$2; shift 2
    for i in $(seq 0 "$runs"); do
        fifo=$(mktemp -u)
        mkfifo "$fifo"
        start_ns=$(date +%s%N)
        "$@" > "$fifo" 2>/dev/null &
        app_pid=$!
        exec 3< "$fifo"
        while read -r line <&3; do
            [ "$line" = READY ] && break
        done
        ready_ns=$(date +%s%N)
        sleep 5
        pids=$(app_pids "$exe_dir")
        # shellcheck disable=SC2086
        pss=$(sum_field Pss $pids)
        # shellcheck disable=SC2086
        rss=$(sum_field Rss $pids)
        count=$(echo "$pids" | wc -w)
        echo "$name $i $(( (ready_ns - start_ns) / 1000000 )) $pss $rss $count"
        # shellcheck disable=SC2086
        kill $pids 2>/dev/null || true
        wait "$app_pid" 2>/dev/null || true
        exec 3<&-
        rm -f "$fifo"
        sleep 1
    done
}

measure qt-widgets "$here/qt/build" "$here/qt/build/hello-widgets"
measure qt-quick "$here/qt/build" "$here/qt/build/hello-quick"
measure qt-quick-software "$here/qt/build" env QT_QUICK_BACKEND=software "$here/qt/build/hello-quick"
measure electron "$electron_dir" "$electron_dir/electron" --no-sandbox "$here/electron"

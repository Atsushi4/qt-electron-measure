#!/bin/sh
# コンテナの中で実行する。各アプリが実行時に読み込むファイルの合計サイズを出す。
# Qt は、実行ファイルと、プロセスが実際にマップした Qt のライブラリとプラグイン。
# Electron は、同梱ランタイムのフォルダ全体とアプリのファイル。
set -eu
here=$(cd "$(dirname "$0")" && pwd)
electron_dir=/opt/electron/node_modules/electron/dist

export DISPLAY=:98
Xvfb :98 -screen 0 1280x800x24 >/dev/null 2>&1 &
xvfb_pid=$!
trap 'kill $xvfb_pid 2>/dev/null || true' EXIT
sleep 1

qt_size() {
    name=$1; shift
    "$@" >/dev/null 2>&1 &
    pid=$!
    sleep 3
    files=$(awk '$6 ~ /^\/opt\/Qt\// || $6 ~ /\/qt\/build\// { print $6 }' "/proc/$pid/maps" | sort -u)
    # shellcheck disable=SC2086
    bytes=$(stat -L -c %s $files | awk '{ s += $1 } END { print s }')
    echo "$name $((bytes / 1024 / 1024))MB $(echo "$files" | wc -l) files"
    kill "$pid"
    wait "$pid" 2>/dev/null || true
}

qt_size qt-widgets "$here/qt/build/hello-widgets"
qt_size qt-quick "$here/qt/build/hello-quick"
echo "electron $(du -sm "$electron_dir" | cut -f1)MB (runtime) + $(du -sk "$here/electron" | cut -f1)kB (app)"

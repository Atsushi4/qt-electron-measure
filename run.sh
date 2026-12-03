#!/bin/sh
# 測定用のコンテナの中でコマンドを実行する。
#   使い方: ./run.sh <コマンド...>
# Qt は、ホストの QT_DIR（既定は ~/Qt/6.12.1）をコンテナの /opt/Qt/6.12.1 に見せる。
here=$(cd "$(dirname "$0")" && pwd)
exec docker run --rm -i \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -v "${QT_DIR:-$HOME/Qt/6.12.1}:/opt/Qt/6.12.1:ro" \
    -v "$here:$here" \
    -w "$here" \
    qt-electron-measure "$@"

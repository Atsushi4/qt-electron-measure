# Qt と Electron の起動時間とメモリの測定

文字 1 行とボタン 1 つのアプリを、Qt Widgets、Qt Quick、Electron で作り、同じコンテナの中で、起動時間とメモリを測ります。

## 結果

| アプリ | 最初の描画までの時間 | メモリ（PSS の合計） | プロセス数 | 実行時に読み込むファイル |
|---|---|---|---|---|
| Qt Widgets（C++ のみ） | 36 ms | 27 MB | 1 | 65 MB |
| Qt Quick（QML、ソフトウェア描画） | 53 ms | 40 MB | 1 | 76 MB |
| Qt Quick（QML、OpenGL を CPU で実行） | 185 ms | 136 MB | 1 | 76 MB |
| Electron 45.5.0 | 256 ms | 262 MB | 6 | 274 MB |

時間とメモリは、慣らしの 1 回を除いた 5 回の中央値です。2026-12-02 に測りました。

測るたびに、数 % は変わります。翌日に測り直したときは、順に 36 ms、54 ms、199 ms、269 ms でした。

条件と、読むときの注意です。

- Qt 6.12.1 の Release ビルド。Ubuntu 24.04 のコンテナ（ホストは WSL2、Core i9-14900）。画面は仮想ディスプレイ（Xvfb）
- GPU は使っていません。Qt Quick の 136 MB は、OpenGL を CPU で実行するライブラリ（llvmpipe）の分を含みます。GPU のある環境での値は測っていません
- メモリは、最初の描画から 5 秒後の、アプリの全プロセスの PSS の合計です
- Qt の「実行時に読み込むファイル」は、実行ファイルと、プロセスが実際に読み込んだ Qt のライブラリとプラグインの合計です。うち約 39 MB は、文字の扱いのためのライブラリ（ICU）です。Electron は、配布用に詰める前のランタイムのフォルダ全体です
- 最小のアプリ 1 種類、1 台、Linux だけの結果です。アプリが大きくなったときの差は分かりません

## ファイル

| フォルダ、ファイル | 内容 |
|---|---|
| `qt/` | Qt Widgets 版（`widgets.cpp`）と Qt Quick 版（`quick.cpp`、`Main.qml`） |
| `electron/` | Electron 版 |
| `Dockerfile` | 測定用のイメージ。Ubuntu 24.04 に、ビルドの道具、Qt が使うライブラリ、Node.js、Electron 45.5.0 を入れる。Qt 本体は入れない |
| `run.sh` | 測定用のコンテナの中でコマンドを実行する |
| `measure.sh` | 最初の描画までの時間と、描画から 5 秒後のメモリを測る |
| `sizes.sh` | 実行時に読み込むファイルの合計サイズを出す |

## 手順

Docker と、Linux 用の Qt 6.12.1（`gcc_64`）が必要です。Qt は `~/Qt/6.12.1` にあるものを使います。別の場所にあるときは、環境変数 `QT_DIR` に、`gcc_64` の 1 つ上のフォルダを指定します。

```sh
docker build -t qt-electron-measure .
./run.sh sh -c 'cmake -S qt -B qt/build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=/opt/Qt/6.12.1/gcc_64 && cmake --build qt/build'
./run.sh ./measure.sh 5
./run.sh ./sizes.sh
```

`measure.sh` は 2 分ほどかかります。出力は、1 行が 1 回の測定で、左から、アプリ名、回、起動時間（ms）、PSS（kB）、RSS（kB）、プロセス数です。回 0 は慣らし運転なので、集計から外します。

各アプリは、最初の描画が済んだ時点で `READY` と出力します。起動時間は、起動からこの行を受け取るまでの時間です。

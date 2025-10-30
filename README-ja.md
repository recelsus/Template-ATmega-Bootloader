# Template ATmega Bootloader

## 概要
ATmega 系最小構成ブートローダーテンプレート。  
AVR アセンブリで実装、CMake によるビルド構成を備えています、独自機能の追加や既存フローへの統合用に是非。初期状態では ATmega328P を対象としています。

## 主な機能
- `PING` / `GO` / ページ単位 `WRITE` を受け付ける UART プロトコル
- 指定時間内にコマンドが来ない場合は自動的にアプリケーションへ制御移譲
- フラッシュのページ消去・書き込み・テンポラリバッファ投入を行うヘルパールーチン
- CMake キャッシュ変数とヘッダーによる一元的なビルド時設定
- `avr-objcopy` / `avr-objdump` を利用した `.hex` `.bin` `.lss` 生成

## 必要環境
- `avr-gcc` と `avr-libc`
- `avr-objcopy` / `avr-objdump`
- `cmake` と `Ninja` もしくは `Make` などのビルドツール

同梱の `toolchain-avr.cmake` は AVR 用ツールが見つからない場合に明示的にエラーを出します。ホストコンパイラで誤ってビルドされるのを防ぐためです。

## ビルド手順
```sh
cmake -S . -B build -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE=toolchain-avr.cmake \
  -DMCU=atmega328p \
  -DF_CPU=16000000 \
  -DUART_BAUD=115200 \
  -DBOOT_KB=2
cmake --build build
```

他のデバイスへ移植する場合は `include/mcu_switch.h` に対象デバイスのレジスタエイリアスを追加し、`MCU` オプションに適切な名称を指定してください。

## 書き込み
ビルド完了後は任意の書き込みツールを利用してください。
`scripts/avrdude.example.sh` に `avrdude` のサンプルスクリプトがあるので、MCU やプログラマ設定、シリアルポートなどを調整して使用します。

## 実行時の挙動
- リセット後、スタック初期化とウォッチドッグ停止、UART 初期化を行います。
- オートブートタイマ中にデータが到着すればコマンドループへ移行し、到着しなければアプリのリセットベクタを検証してからジャンプします。
- プロトコルのジャンプテーブルで受信コマンドを振り分けるため、ハンドラの追加や差し替えが容易です。

## 設定項目
CMake オプションで以下を調整できます。
- `F_CPU`: CPU クロック (Hz)。UART 分周や遅延ルーチンに反映されます。
- `UART_BAUD`: UART 通信速度
- `BOOT_KB`: ブートセクション容量 (KiB)。`calc_boot_start` でスタートアドレスに変換されます。

アセンブリ側で調整する場合は次のシンボルを上書きしてください。
- `AUTOBOOT_MS`: 自動ジャンプまでの待ち時間 (デフォルト 1000ms)
- `PAGE_SIZE_BYTES`: ページサイズ (デフォルト 256 バイト)

## 拡張
新しいプロトコルコマンドは `src/protocol.S` の `jump_table` に追記し、必要に応じて `include/mcu_switch.h` にデバイス固有レジスタのエイリアスを追加してください。


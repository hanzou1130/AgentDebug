# RH850F1KMS-1 ビルド情報

## ビルド日時
2025-12-02 21:30:00

## ビルドステータス
✅ **成功** (Build & Flash & Run)

## 出力ファイル

| ファイル | サイズ | 説明 |
|---------|--------|------|
| `output/rh850_app.abs` | 6,684 bytes | 実行可能ファイル（デバッグ情報含む） |
| `output/rh850_app.map` | 1,173 bytes | メモリマップファイル |
| `output/rh850_app.lst` | 1,450 bytes | リンカリストファイル |
| `output/rh850_app.hex` | 1,467 bytes | 書き込み用HEXファイル |

## ツールチェーン情報

### コンパイラ
- **コンパイラ**: Renesas CC-RH V2.07.00
- **リンカ**: Renesas Optimizing Linker W3.07.00
- **パス**: `C:\Program Files (x86)\Renesas Electronics\CS+\CC\CC-RH\V2.07.00`

### フラッシュ書き込みツール
- **ツール**: Renesas Flash Programmer CLI V3.19
- **パス**: `C:\Program Files (x86)\Renesas Electronics\Programming Tools\Renesas Flash Programmer V3.19\rfp-cli.exe`

## E2エミュレータ接続情報

### 接続設定 (成功)
| 項目 | 設定値 | 備考 |
|------|--------|------|
| **デバイス** | RH850F1KMS-1 (R7F701692) | |
| **ツール** | E2 Emulator | ID: 1GS008121D |
| **インターフェース** | 2 wire UART | |
| **メインクロック** | **20.0 MHz** | ⚠️ 16MHzでは接続不可 |
| **電源電圧** | 5.0 V | |
| **通信速度** | 1,000,000 bps | 自動設定 |

### 接続コマンド例
```powershell
& "rfp-cli.exe" -device "RH850" -tool e2 -vo 5.0 -osc 20.0 -sig
```

## システムクロック設定

### 変更履歴
- **2025-12-02**: メインクロック周波数を 16MHz から 20MHz に変更
  - `system_rh850f1kms1.h`: `MAIN_OSC_FREQ` を `20000000UL` に変更
  - `flash_hex.ps1`: `-osc` オプションを `20.0` に変更

### 現在の設定
- **メインオシレータ**: 20MHz
- **PLL出力**: 120MHz (20MHz × 12 ÷ 2)
- **CPUクロック**: 120MHz

## ビルドスクリプト修正履歴

### 1. HEXファイル生成の追加
- `build.ps1` に `rlink` を使用したHEX変換機能を追加
- `objcopy` がない環境でもHEX生成が可能に

### 2. スタックセクションの修正
- `startup_rh850f1kms1.asm` の `.stack` セクション定義を修正
- `linker_rh850f1kms1.sub` のセクション配置を調整

### 3. 書き込みスクリプトの修正
- `flash_hex.ps1` に `-run` オプションを追加（書き込み後自動実行）
- クロック周波数を 20.0MHz に修正
- **重要**: `-nocheck-range` オプションを追加
  - HEXファイルにRAM領域（.data）が含まれているため、書き込み時にエラーになるのを回避
  - RFPはFlash領域のみを書き込み、RAM領域のレコードは無視または警告のみで処理

## 次のステップ

### 動作確認
1. `.\build.ps1` でビルド
2. `.\flash_hex.ps1` で書き込み＆実行
3. ターゲットボード上のLEDが点滅することを確認

### デバッグ
- CS+ IDEを使用する場合も、接続設定で **メイン・クロック周波数: 20.00 MHz** を指定すること

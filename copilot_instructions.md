# Copilot Instructions

以下の指示に従って開発を支援してください。

## 基本ルール
- **言語**: 日本語で出力してください。
- **報告**: 処理ごとに進捗や結果を報告してください。

## プロジェクト環境
- **ターゲットデバイス**: Renesas RH850 R7F701962
- **ビルドツール**: Renesas CC-RH (CS+ for CC)
  - Path: `C:\Program Files (x86)\Renesas Electronics\CS+\CC\CC-RH\V2.07.00\bin\ccrh.exe`
- **デバッガ**: Renesas CS+ Debugger
- **参照マニュアル**: REN_r01uh0684jj0130-rh850f1kh-rh850f1km_MAH_20210930.pdf

## コーディング規約 & 注意点
- 生成するコードは RH850F1KMS-1 の仕様に適合させてください。
- ビルドスクリプトは PowerShell (`build.ps1`) を使用しています。
- スタートアップルーチンやリンカスクリプトは CC-RH コンパイラ向けに記述してください。

# Integration Test Report (2026-02-08)

- 実行日: 2026-02-08
- 実行者: Codex
- 対象コミット: `eb76ef3`
- 実行コマンド:
  - `godot_console --headless --path . -s tests/run_tests.gd --quit-after 240`

## 対象

- `IT-001`〜`IT-004` (`tests/integration/test_main_flow.gd`)

## 結果

- 実行件数: 4
- 成功: 4
- 失敗: 0

## 確認できた内容

- タイトル→村→会話遷移
- 3ターン会話完走
- 欠損音声時の継続
- セーブ/ロード復元

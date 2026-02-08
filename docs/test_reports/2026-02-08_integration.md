# Integration Test Report (2026-02-08)

- 実行日: 2026-02-08
- 実行者: Codex
- 対象コミット: 作業ツリー (post-`a33bc0c`)
- 実行コマンド:
  - `godot_console --headless --path . -s tests/run_tests.gd --quit-after 240`

## 対象

- `IT-001`〜`IT-005` (`tests/integration/test_main_flow.gd`)

## 結果

- 実行件数: 5
- 成功: 5
- 失敗: 0

## 確認できた内容

- タイトル→村→会話遷移
- 3ターン会話完走
- 欠損音声時の継続
- セーブ/ロード復元
- 会話フィルタ不一致時のフォールバック

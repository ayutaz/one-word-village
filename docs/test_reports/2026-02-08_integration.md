# Integration Test Report (2026-02-08)

- 実行日: 2026-02-08
- 実行者: Codex
- 対象コミット: `working-tree`
- 実行コマンド:
  - `pwsh -File tools/run_tests.ps1`

## 対象

- `IT-001`〜`IT-006` (`tests/integration/test_main_flow.gd`)

## 結果

- 実行件数: 6
- 成功: 6
- 失敗: 0

## 確認できた内容

- タイトル→村→会話遷移
- 3ターン会話完走
- 欠損音声時の継続
- セーブ/ロード復元
- 会話フィルタ不一致時のフォールバック
- 噂可視化マップへの反映

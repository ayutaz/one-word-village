# ひとこと村 ロードマップ & タスク整理 (Godot 4.6 / Windows / 2D / GDScript)

- 作成日: 2026-02-08
- 最終更新日: 2026-02-08
- 前提仕様: `docs/hitokoto_village_godot46_spec.md`
- 前提調査: `docs/hitokoto_village_godot46_technical_research.md`
- テスト方針: `docs/hitokoto_village_test_strategy.md`

## 1. ゴール

- MVP受け入れ基準を満たすWindows向け2D会話ゲームを完成させる
- 品質ゲート (`format/lint/unit/integration`) を常時通過できる状態を維持する
- 残タスク (`pre-commit/CI/JSON検証/Windows export`) を優先して閉じる

## 2. 現在の実装スナップショット (2026-02-08)

- 主要コミット: `a33bc0c`, `eb76ef3`, `f7acaa1`, `f3c11a0`
- 実装済み:
  - 2Dシーン: `Main`, `Title`, `Village`, `ConversationPanel`, `DayResult`, `Result`
  - コアスクリプト: `game_state`, `dialogue_repository`, `dialogue_controller`, `audio_controller`, `save_service`
  - データ: NPC定義 + 会話JSON (3NPC)
  - テスト基盤: ヘッドレス実行ランナー + Unit/Integration
  - 品質: `gdformat`, `gdlint`, `tools/quality.ps1`, `tools/validate_dialogues.py`
  - 運用: pre-commitフック (`.githooks/pre-commit`) + CI (`.github/workflows/quality.yml`)
  - 配布: `export_presets.cfg` + `tools/export_windows.ps1`
- 実行結果:
  - `pwsh -File tools/quality.ps1 -Task check`: 通過
  - `pwsh -File tools/run_tests.ps1`: `18/18 pass`
  - `pwsh -File tools/export_windows.ps1`: Windowsエクスポート成功

## 3. タスク進捗一覧

### 3.1 機能タスク

| ID | タスク | 状態 | 補足 |
|---|---|---|---|
| T-001 | フォルダ構成作成 | 完了 | `scenes/`, `scripts/`, `data/`, `audio/`, `tests/` を整備 |
| T-002 | `game_state.gd` (Autoload) 実装 | 完了 | 日次・判定・snapshot API 実装済み |
| T-003 | `Main.tscn` + 画面遷移実装 | 完了 | タイトル/村/会話/結果遷移が動作 |
| T-004 | `dialogue_repository.gd` 実装 | 完了 | JSON読込/検索/フォールバック実装済み |
| T-005 | `ConversationPanel.tscn` 実装 | 完了 | 3択UIとログ表示を実装 |
| T-006 | `dialogue_controller.gd` 実装 | 完了 | 3ターン会話進行を実装 |
| T-007 | 効果反映ロジック実装 | 完了 | `relation/mood/rumor/village_tone` 更新 |
| T-008 | 日次進行・クリア/失敗判定 | 完了 | Day進行と終了判定を実装 |
| T-009 | `audio_controller.gd` 実装 | 完了 | 欠損音声フォールバック含む |
| T-010 | `save_service.gd` 実装 | 完了 | `user://save_01.json` 保存/復元 |
| T-011 | 異常系フォールバック実装 | 完了 | JSON欠損/音声欠損/保存破損を処理 |
| T-012 | 受け入れテスト実施 | 進行中 | 手動受け入れチェックのみ残件 |
| T-013 | Windowsエクスポート設定 | 完了 | preset/スクリプト整備と実行確認済み |
| T-015 | デバッグオーバーレイ実装 | 未着手 | 開発効率向上タスク |
| T-016 | ログ整備 (カテゴリ別) | 未着手 | 運用性向上タスク |
| T-017 | バランス調整パラメータ外部化 | 未着手 | 調整コスト削減タスク |
| T-018 | ローカルLLM API連携 | 将来 | 次フェーズ |
| T-019 | 噂可視化マップ | 将来 | 次フェーズ |
| T-020 | 立ち絵アニメ同期 | 将来 | 次フェーズ |

### 3.2 品質タスク

| ID | タスク | 状態 | 補足 |
|---|---|---|---|
| Q-001 | テスト基盤導入 | 完了 | `tests/run_tests.gd` でヘッドレス実行可能 |
| Q-002 | Unitテスト実装 (`UT-001`〜`UT-012`) | 完了 | 追加UT含め13件通過 |
| Q-003 | Integrationテスト実装 (`IT-001`〜`IT-004`) | 完了 | 追加IT含め5件通過 |
| Q-004 | テストレポート運用 | 完了 | `docs/test_reports/2026-02-08_*.md` を追加済み |
| Q-005 | Formatter導入 (`gdformat`) | 完了 | `tools/quality.ps1` で運用中 |
| Q-006 | Linter導入 (`gdlint`) | 完了 | `tools/quality.ps1` で運用中 |
| Q-007 | 型厳格化ルール適用 | 保留 | 実装優先で動的呼び出しを採用。次段で再設計 |
| Q-008 | pre-commit導入 | 完了 | `tools/pre_commit.ps1` + `.githooks/pre-commit` を実装 |
| Q-009 | CI品質ゲート導入 | 完了 | `.github/workflows/quality.yml` を追加 |
| Q-010 | 会話JSONバリデーション導入 | 完了 | `tools/validate_dialogues.py` を品質ゲートへ統合 |

## 4. 現在のタスクボード (2026-02-08)

### 4.1 Now (着手中)

| 優先 | ID | タスク | 完了条件 |
|---|---|---|---|
| 1 | T-012 | 受け入れテストの手動完了 | 仕様9.1/9.2の手動確認を完了 |
| 2 | Q-007 | 型厳格化ルールの再適用 | 動的呼び出し箇所の削減方針を確定 |

### 4.2 Next (次スプリント)

| 優先 | ID | タスク | 完了条件 |
|---|---|---|---|
| 1 | T-015 | デバッグオーバーレイ実装 | 開発時に主要値を可視化 |
| 2 | T-016 | ログ整備 (カテゴリ別) | 追跡可能なログ出力基盤 |
| 3 | T-017 | バランス調整パラメータ外部化 | 設定JSON化して再調整容易化 |

### 4.3 Later (余力)

| ID | タスク |
|---|---|
| T-018 | ローカルLLM API連携 |
| T-019 | 噂可視化マップ |
| T-020 | 立ち絵アニメ同期 |

## 5. マイルストーン再整理

| MS | 期間 | 状態 | 到達目標 |
|---|---|---|---|
| M1 | 2026-02-09 〜 2026-02-15 | 前倒し完了 | 基盤実装 + format/lint |
| M2 | 2026-02-16 〜 2026-02-22 | 前倒し完了 | 会話ループ + Unitテスト |
| M3 | 2026-02-23 〜 2026-03-01 | 前倒し完了 | Integration + pre-commit + JSON検証を完了 |
| M4 | 2026-03-02 〜 2026-03-08 | 進行中 | CIゲート + Windows export 完了。受け入れ手動確認が残件 |

## 6. 直近の実行順

1. 受け入れチェックリストを実機で完了し、`docs/test_reports/2026-02-08_acceptance.md` を更新する (T-012)
2. 型厳格化の再設計を行い、`main/dialogue_controller` の動的呼び出し箇所を削減する (Q-007)
3. デバッグオーバーレイで日次パラメータを可視化する (T-015)

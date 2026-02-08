# ひとこと村 ロードマップ & タスク整理 (Godot 4.6 / Windows / 2D / GDScript)

- 作成日: 2026-02-08
- 最終更新日: 2026-02-08
- 前提仕様: `docs/hitokoto_village_godot46_spec.md`
- 前提調査: `docs/hitokoto_village_godot46_technical_research.md`
- テスト方針: `docs/hitokoto_village_test_strategy.md`

## 1. ゴール

- MVP受け入れ基準を満たすWindows向け2D会話ゲームを完成させる
- 品質ゲート (`format/lint/unit/integration`) を常時通過できる状態を維持する
- 追加開発効率タスク (デバッグ/ログ/調整外部化) を反映する

## 2. 現在の実装スナップショット (2026-02-08)

- 主要コミット: `0434ae9`, `a5c634a`, `a33bc0c`, `eb76ef3`, `f7acaa1`, `f3c11a0`, `9fb4cf2`, `170c293`, `3017680`
- 実装済み:
  - 2Dシーン: `Main`, `Title`, `Village`, `ConversationPanel`, `DayResult`, `Result`
  - 村UI拡張: `RumorMap` で噂強度を可視化
  - 開発支援: `DebugOverlay` (F3トグル)
  - コアスクリプト: `game_state`, `dialogue_repository`, `dialogue_controller`, `audio_controller`, `save_service`
  - 運用補助: `game_logger` (カテゴリ別ログ)
  - データ: NPC定義 + 会話JSON (3NPC)
  - バランス設定: `data/balance.json` に閾値/初期値/選択肢効果を外部化
  - テスト基盤: ヘッドレス実行ランナー + Unit/Integration/Acceptance
  - 品質: `gdformat`, `gdlint`, `tools/quality.ps1`, `tools/validate_dialogues.py`
  - 運用: pre-commitフック (`.githooks/pre-commit`) + CI (`.github/workflows/quality.yml`)
  - 配布: `export_presets.cfg` + `tools/export_windows.ps1`
- 実行結果:
  - `pwsh -File tools/quality.ps1 -Task check`: 通過
  - `pwsh -File tools/run_tests.ps1`: `27/27 pass`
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
| T-012 | 受け入れテスト実施 | 完了 | `AT-001`〜`AT-007` 自動実行を追加 |
| T-013 | Windowsエクスポート設定 | 完了 | preset/スクリプト整備と実行確認済み |
| T-015 | デバッグオーバーレイ実装 | 完了 | `scenes/DebugOverlay.tscn`, `scripts/debug_overlay.gd` |
| T-016 | ログ整備 (カテゴリ別) | 完了 | `scripts/game_logger.gd` 導入と各層反映 |
| T-017 | バランス調整パラメータ外部化 | 完了 | `data/balance.json` を `game_state/dialogue_controller` が参照 |
| T-018 | ローカルLLM API連携 | 将来 | 次フェーズ |
| T-019 | 噂可視化マップ | 完了 | 村画面に噂強度の可視化UIを実装 |
| T-020 | 立ち絵アニメ同期 | 将来 | 次フェーズ |

### 3.2 品質タスク

| ID | タスク | 状態 | 補足 |
|---|---|---|---|
| Q-001 | テスト基盤導入 | 完了 | `tests/run_tests.gd` でヘッドレス実行可能 |
| Q-002 | Unitテスト実装 (`UT-001`〜`UT-013`) | 完了 | 13件通過 |
| Q-003 | Integrationテスト実装 (`IT-001`〜`IT-006`) | 完了 | 6件通過 |
| Q-004 | テストレポート運用 | 完了 | `docs/test_reports/2026-02-08_*.md` を追加済み |
| Q-005 | Formatter導入 (`gdformat`) | 完了 | `tools/quality.ps1` で運用中 |
| Q-006 | Linter導入 (`gdlint`) | 完了 | `tools/quality.ps1` で運用中 |
| Q-007 | 型厳格化ルール適用 | 完了 | `scripts/` 内の動的 `call` 呼び出しを解消 |
| Q-008 | pre-commit導入 | 完了 | `tools/pre_commit.ps1` + `.githooks/pre-commit` を実装 |
| Q-009 | CI品質ゲート導入 | 完了 | `.github/workflows/quality.yml` を追加 |
| Q-010 | 会話JSONバリデーション導入 | 完了 | `tools/validate_dialogues.py` を品質ゲートへ統合 |
| Q-011 | テストリーク警告解消 | 完了 | UnitテストのNode解放を追加し、verboseでリーク0件を確認 |

## 4. 現在のタスクボード (2026-02-08)

### 4.1 Now (着手中)

| 優先 | ID | タスク | 完了条件 |
|---|---|---|---|
| 1 | T-018 | ローカルLLM API連携の設計 | オフライン会話から差し替え可能なI/Fを定義 |

### 4.2 Next (次スプリント)

| 優先 | ID | タスク | 完了条件 |
|---|---|---|---|
| 1 | T-020 | 立ち絵アニメ同期 | 会話テンポに同期した演出追加 |
| 2 | T-021 | セーブスロット複数化 | 複数進行データの保存/読込を切替可能にする |
| 3 | T-022 | バランスプリセット切替 | 調整セットを切替可能にする |

### 4.3 Later (余力)

| ID | タスク |
|---|---|
| T-023 | 受け入れテストの実機長時間運用 |
| T-024 | UI演出のアクセシビリティ改善 |
| T-025 | 入力デバイス拡張 (ゲームパッド) |

## 5. マイルストーン再整理

| MS | 期間 | 状態 | 到達目標 |
|---|---|---|---|
| M1 | 2026-02-09 〜 2026-02-15 | 前倒し完了 | 基盤実装 + format/lint |
| M2 | 2026-02-16 〜 2026-02-22 | 前倒し完了 | 会話ループ + Unitテスト |
| M3 | 2026-02-23 〜 2026-03-01 | 前倒し完了 | Integration + pre-commit + JSON検証を完了 |
| M4 | 2026-03-02 〜 2026-03-08 | 完了 | CIゲート + Windows export + Acceptance自動化 + 開発支援タスクを完了 |

## 6. 直近の実行順

1. `T-018` の接続設計と失敗時フォールバック方針を定義する
2. `T-020` の演出設計と最小実装範囲を定義する
3. Windowsエクスポートの定期スモーク手順をCI/運用へ組み込む

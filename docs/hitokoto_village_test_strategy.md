# ひとこと村 品質・テスト戦略 (Godot 4.6 / Windows / 2D / GDScript)

- 作成日: 2026-02-08
- 最終更新日: 2026-02-08
- 対象仕様: `docs/hitokoto_village_godot46_spec.md`
- 対象ロードマップ: `docs/hitokoto_village_godot46_roadmap.md`

## 1. 方針

- 最低限のユニットテストを必須にし、回帰を早期検知する
- 受け入れテストだけに依存せず、ロジック層を自動テストで守る
- `formatter/linter/pre-commit/CI` を品質ゲートとして必須化する
- 会話JSONはスキーマ検証を通過したもののみ採用する

## 2. 品質レベル

| レベル | 目的 | 対象 |
|---|---|---|
| Static | スタイル/構文/型の早期検出 | `gdformat`, `gdlint`, 型注釈ルール, JSONバリデーション |
| Unit | ロジック単体の正しさ | `game_state.gd`, `dialogue_repository.gd`, `dialogue_controller.gd`, `save_service.gd` |
| Integration | 画面間連携と会話進行 | `Main` / `Village` / `ConversationPanel` の遷移 |
| Acceptance | 仕様達成確認 | 仕様書の受け入れ項目 (9章) |

## 3. 品質手段の調査と採用

| 項目 | 候補 | 採用 |
|---|---|---|
| フォーマット | `gdformat` | 採用 |
| リント | `gdlint` | 採用 |
| テストランナー | GDScript向けテストランナー (例: GUT系) | 採用 |
| コミット前チェック | `pre-commit` フック | 採用 |
| CI実行 | GitHub Actions等で品質ジョブ実行 | 採用 |
| 入力データ検証 | JSONバリデーションスクリプト | 採用 |

結論:
- MVPでは上記6項目をすべて導入前提とする
- どれか1つでも未導入の場合は「品質ゲート未達」と扱う

### 3.1 導入ステータス (2026-02-08)

| 項目 | 状態 | 補足 |
|---|---|---|
| `gdformat` / `gdlint` | 導入済み | `tools/quality.ps1` で実行 |
| Unitテスト | 導入済み | `UT-001`〜`UT-013` を実装済み |
| Integrationテスト | 導入済み | `IT-001`〜`IT-006` を実装済み |
| Acceptanceテスト | 導入済み | `AT-001`〜`AT-007` を実装済み |
| テストレポート運用 | 導入済み | `docs/test_reports/2026-02-08_*.md` を記録 |
| pre-commit | 導入済み | `.githooks/pre-commit` + `tools/pre_commit.ps1` |
| CI品質ジョブ | 導入済み | `.github/workflows/quality.yml` |
| JSONバリデーション専用ステップ | 導入済み | `tools/validate_dialogues.py` |

## 4. 静的品質チェック最低要件

| SQ-ID | チェック | 期待結果 |
|---|---|---|
| SQ-001 | `gdformat --check` | 差分なしで通過 |
| SQ-002 | `gdlint` | 警告/エラーなし |
| SQ-003 | 型注釈優先ルール | 主要ロジックで型注釈を優先し、必要箇所のみ動的呼び出しを許容 |
| SQ-004 | 会話JSONバリデーション | 必須キー欠損を検知し失敗扱い |
| SQ-005 | pre-commit実行 | format/lint/unit失敗時にコミット中止 |
| SQ-006 | CI品質ジョブ | format/lint/unit/integration が通過 |

## 5. ユニットテスト最低要件

### 5.1 対象と必須ケース

| UT-ID | 対象 | ケース | 期待結果 |
|---|---|---|---|
| UT-001 | `game_state` | `relation/mood/rumor/village_tone` 加算 | 指定値が正しく加算される |
| UT-002 | `game_state` | 上下限クランプ | 範囲外入力が制限値に収まる |
| UT-003 | `game_state` | Day進行 | 会話上限で日次遷移する |
| UT-004 | `game_state` | クリア判定 | `village_tone >= 70` でクリア |
| UT-005 | `game_state` | 失敗判定 | Day7未達で失敗 |
| UT-006 | `dialogue_repository` | 正常JSON読込 | 会話データが取得できる |
| UT-007 | `dialogue_repository` | 必須キー欠損 | フォールバック/エラー応答する |
| UT-008 | `dialogue_controller` | ターン進行 | 3ターン以上進行できる |
| UT-009 | `dialogue_controller` | 候補不足時 | 汎用会話へフォールバックする |
| UT-010 | `save_service` | 正常保存/復元 | 同一状態を復元できる |
| UT-011 | `save_service` | 破損JSON | クラッシュせず初期化導線へ移る |
| UT-012 | `save_service` | `version` 不一致 | 初期化またはマイグレーション処理に入る |
| UT-013 | `dialogue_repository` | フィルタ候補取得 | 場所/話題の候補を列挙できる |

### 5.2 最低基準

- `UT-001` 〜 `UT-013` を全て自動実行できる
- 失敗時に原因を特定できるメッセージを出力する
- 主要ロジック (`game_state`, `save_service`) の分岐を網羅する

## 6. 統合テスト項目 (最低限)

| IT-ID | シナリオ | 期待結果 |
|---|---|---|
| IT-001 | タイトル→村→会話遷移 | 遷移失敗なし |
| IT-002 | 3ターン会話完走 | 進行停止なし |
| IT-003 | 音声欠損会話 | テキストのみで継続 |
| IT-004 | セーブ→再起動→ロード | 状態が一致 |
| IT-005 | フィルタ不一致時の会話開始 | フォールバック会話へ切替 |
| IT-006 | 噂可視化マップ更新 | 会話結果が村画面の噂強度へ反映される |

## 7. 受け入れテスト項目

- `docs/hitokoto_village_godot46_spec.md` の 9.1 / 9.2 を採用
- 実施結果は `docs/test_reports/` に記録する

## 8. 実行順序 (ローカル/CI共通)

1. `pwsh -File tools/quality.ps1 -Task check` (`SQ-001`〜`SQ-004`)
2. `pwsh -File tools/run_tests.ps1` (Unit + Integration + Acceptance)

## 9. 運用ルール

- 実装タスク完了前に対応ユニットテストを追加する
- 修正コミットには対象 `SQ-ID/UT-ID/IT-ID` をPR本文に記録する
- pre-commit失敗時はコミットを禁止する
- CI失敗時はマージを禁止する
- リリース候補は Static + Unit + Integration + Acceptance を通過したもののみとする

## 10. タスク紐付け

| タスク | 品質対応 |
|---|---|
| Q-005, Q-006 | SQ-001, SQ-002 |
| Q-007 | SQ-003 |
| Q-010 | SQ-004 |
| Q-008 | SQ-005 |
| Q-009 | SQ-006 |
| T-002, T-007, T-008 | UT-001〜UT-005 |
| T-004, T-006, T-011 | UT-006〜UT-009 |
| T-010, T-011 | UT-010〜UT-012 |
| T-003, T-005, T-009 | IT-001〜IT-003 |
| T-012, T-013, T-019 | IT-004/IT-005/IT-006 + Acceptance |

## 11. 最新実行結果 (2026-02-08)

- `pwsh -File tools/quality.ps1 -Task check`: 通過
- `pwsh -File tools/run_tests.ps1`: `27/27 pass`
- `godot_console --headless --verbose --path . -s tests/run_tests.gd --quit-after 240`: リーク警告なし
- `pwsh -File tools/export_windows.ps1`: 成功 (`build/windows/OneWordVillage.exe`)
- 残課題: 次フェーズ機能 (`T-018`, `T-020`)

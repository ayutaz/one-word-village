# ひとこと村 テスト戦略 (Godot 4.6 / Windows / 2D / GDScript)

- 作成日: 2026-02-08
- 対象仕様: `docs/hitokoto_village_godot46_spec.md`
- 対象ロードマップ: `docs/hitokoto_village_godot46_roadmap.md`

## 1. 方針

- 最低限のユニットテストを必須にし、回帰を早期検知する
- 受け入れテストだけに依存せず、ロジック層を自動テストで守る
- 2D UIは統合テストと手動確認で補完する

## 2. テストレベル

| レベル | 目的 | 対象 |
|---|---|---|
| Unit | ロジック単体の正しさ | `game_state.gd`, `dialogue_repository.gd`, `dialogue_controller.gd`, `save_service.gd` |
| Integration | 画面間連携と会話進行 | `Main` / `Village` / `ConversationPanel` の遷移 |
| Acceptance | 仕様達成確認 | 仕様書の受け入れ項目 (9章) |

## 3. テスト手段の調査と採用

| 候補 | 特徴 | 採用可否 |
|---|---|---|
| Godot標準スクリプト実行 | 依存追加が少ないが、アサートやレポート整備が必要 | 補助用途で採用 |
| GDScript向けテストランナー (例: GUT系) | テスト整理と実行自動化がしやすい | 主採用 |

結論:
- MVPでは「GDScript向けテストランナー」を導入し、Unit/Integrationを自動化する
- 手動確認が必要なUI体験はAcceptanceで補完する

## 4. ユニットテスト最低要件

### 4.1 対象と必須ケース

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

### 4.2 最低基準

- `UT-001` 〜 `UT-012` を全て自動実行できる
- 失敗時に原因を特定できるメッセージを出力する
- 主要ロジック (`game_state`, `save_service`) の分岐を網羅する

## 5. 統合テスト項目 (最低限)

| IT-ID | シナリオ | 期待結果 |
|---|---|---|
| IT-001 | タイトル→村→会話遷移 | 遷移失敗なし |
| IT-002 | 3ターン会話完走 | 進行停止なし |
| IT-003 | 音声欠損会話 | テキストのみで継続 |
| IT-004 | セーブ→再起動→ロード | 状態が一致 |

## 6. 受け入れテスト項目

- `docs/hitokoto_village_godot46_spec.md` の 9.1 / 9.2 を採用
- 実施結果は `docs/test_reports/` に記録する

## 7. 運用ルール

- 実装タスク完了前に対応ユニットテストを追加する
- 修正コミットには対象UT-ID/IT-IDをコミットメッセージまたはPR本文に記録する
- リリース候補は Unit + Integration + Acceptance を通過したもののみとする

## 8. タスク紐付け

| タスク | テスト対応 |
|---|---|
| T-002, T-007, T-008 | UT-001〜UT-005 |
| T-004, T-006, T-011 | UT-006〜UT-009 |
| T-010, T-011 | UT-010〜UT-012 |
| T-003, T-005, T-009 | IT-001〜IT-003 |
| T-012, T-013 | IT-004 + Acceptance |

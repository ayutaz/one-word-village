# ひとこと村 仕様書 (Godot 4.6 / Windows / 2D)

- 版数: v0.5
- 作成日: 2026-02-08
- 最終更新日: 2026-02-08
- 対象エンジン: Godot 4.6
- 参照企画書: `docs/hitokoto_village_godot46_plan.md`
- 参照調査: `C:\Users\yuta\Desktop\godot46_research_summary.md`
- 参照テスト戦略: `docs/hitokoto_village_test_strategy.md`

## 1. 目的とスコープ

### 1.1 目的
「ひとこと村」を短期間で成立させるため、MVP実装に必要な仕様を明文化する。

### 1.2 スコープ (MVP)
- 村画面でNPCを選び、短い会話を進行できる
- ひとこと選択に応じてパラメータが変化する
- 会話テキストと音声再生を提供する
- 日次進行と簡易クリア条件を提供する
- セーブ/ロードを提供する
- 2Dのみで画面/演出を実装する

### 1.3 スコープ外 (MVPでは未対応)
- リアルタイムLLM自動生成会話
- Live2D同期
- 3Dシーン/3D物理/3Dカメラ
- オンラインランキング
- モバイル/コンソール展開

## 2. 対応プラットフォーム

- Windows 10/11

備考:
- 実装はWindows向け固定。Web/モバイル/コンソールは次フェーズで再評価する。

## 3. 用語定義

- `ターン`: 1回の「プレイヤー選択 → NPC返答」の単位
- `1日`: 規定回数の会話後に日次結果画面へ遷移する進行単位
- `relation`: 主人公とNPCの関係値
- `mood`: NPCの現在気分値
- `rumor`: 話題ごとの噂強度
- `village_tone`: 村全体の雰囲気指数

## 4. 機能要件

### 4.1 機能一覧

| ID | 機能 | 内容 |
|---|---|---|
| FR-001 | タイトル画面 | `はじめる` / `つづき` / `おわる` |
| FR-002 | 村画面 | NPC一覧表示、クリックで会話開始 |
| FR-003 | 会話進行 | 1会話3ターン以上、選択肢3件表示 |
| FR-004 | 効果反映 | 選択に応じて `relation` `mood` `rumor` `village_tone` を更新 |
| FR-005 | 音声再生 | ターンごとに任意音声を再生。未設定時はフォールバック |
| FR-006 | 日次進行 | 規定会話数で日次結果画面へ遷移 |
| FR-007 | クリア判定 | 日数制限内の目標達成判定 |
| FR-008 | セーブ/ロード | `user://save_01.json` へ保存・復元 |
| FR-009 | フィルタ | 場所または話題タグの最低1軸で会話候補を絞り込み |
| FR-010 | 例外処理 | 不正JSON/欠損音声時の継続可能な失敗処理 |
| FR-011 | 噂可視化マップ | 村画面で `rumor` の強度を可視化する |

### 4.2 会話仕様

1. NPC選択時に会話候補を取得する
2. 候補から現在条件に一致するデータを1件選出する
3. 選択肢を3件表示する
4. プレイヤー選択後、対応する返答を表示し音声再生する
5. 効果値をゲーム状態へ反映する
6. ターン終了条件に達するまで継続する

制約:
- 1会話につき3ターン以上
- 候補不足時は汎用会話へフォールバック

### 4.3 パラメータ更新仕様

- `relation[npc_id]`: -100〜100
- `mood[npc_id]`: -100〜100
- `rumor[topic_id]`: 0〜100
- `village_tone`: 0〜100

更新規則:
- 各ターンの `effects` を加算
- 更新後に上下限でクランプ
- 日次終了時に `mood` は自然減衰 (例: -1)

### 4.4 進行仕様

- 1日あたり会話回数上限: 3回
- 初期日数: Day 1
- 最大日数: Day 7
- クリア条件:
  - `village_tone >= 70` または
  - 任意NPC `relation >= 80`
- 失敗条件:
  - Day 7終了時点でクリア条件未達

備考:
- 上記の初期値/閾値は `data/balance.json` で外部設定できる。

## 5. 画面仕様

### 5.1 画面一覧

| 画面ID | シーン名 | 主目的 |
|---|---|---|
| SC-001 | `Main` | 画面遷移と共通管理 |
| SC-002 | `Title` | 開始/再開/終了 |
| SC-003 | `Village` | NPC選択、現在状態確認 |
| SC-004 | `ConversationPanel` | 会話ログと選択肢提示 |
| SC-005 | `DayResult` | 日次結果表示 |
| SC-006 | `Result` | クリア/失敗表示 |

### 5.2 村画面コンポーネント

- NPCボタン (3人以上)
- 日数表示
- `village_tone` ゲージ
- 噂マップ (topicごとの強度表示)
- 話題タグ/場所フィルタUI
- メニュー (`セーブ`, `タイトルへ`)

### 5.3 会話画面コンポーネント

- NPC名ラベル
- 会話ログ (`RichTextLabel`)
- 選択肢ボタン x3
- 音声再生状態表示
- 自動再生ON/OFFトグル

## 6. データ仕様

### 6.1 リソース配置

- `res://data/npcs.json`
- `res://data/dialogues/*.json`
- `res://audio/<npc_id>/*.ogg`

### 6.2 会話JSON仕様

```json
{
  "id": "dlg_baker_weather_001",
  "npc_id": "baker",
  "location": "square",
  "topic": "weather",
  "turns": [
    {
      "player_line_id": "greet_soft",
      "player_text": "今日はいい天気だね。",
      "npc_text": "うん、パンもよく焼けそう。",
      "audio": "res://audio/baker/weather_01.ogg",
      "effects": {
        "relation": 1,
        "mood": 1,
        "rumor_weather": 0,
        "village_tone": 1
      }
    }
  ]
}
```

必須キー:
- `id`
- `npc_id`
- `turns`

任意キー:
- `location`
- `topic`
- `audio`
- `effects`

### 6.3 セーブデータ仕様

```json
{
  "version": 1,
  "day": 3,
  "talks_today": 1,
  "relation": { "baker": 12, "guard": 3, "florist": 8 },
  "mood": { "baker": 6, "guard": -2, "florist": 5 },
  "rumor": { "weather": 10, "festival": 4 },
  "village_tone": 42,
  "history": [
    "day1:baker/weather/greet_soft",
    "day2:guard/festival/ask_news"
  ]
}
```

仕様:
- 保存先: `user://save_01.json`
- `version` 不一致時はマイグレーションまたは初期化
- 破損時は「ロード失敗」通知後に新規開始へ遷移

## 7. 技術仕様

### 7.1 スクリプト責務

- `scripts/game_state.gd` (Autoload)
  - ゲーム状態の単一管理
  - パラメータ更新と進行判定
- `scripts/dialogue_repository.gd`
  - 会話データ読込と検索
- `scripts/dialogue_controller.gd`
  - 1会話のターン進行制御
- `scripts/audio_controller.gd`
  - 音声再生/停止/フォールバック
- `scripts/save_service.gd`
  - JSON保存と復元
- `scripts/debug_overlay.gd`
  - 開発時パラメータ可視化 (F3で表示切替)
- `scripts/game_logger.gd`
  - カテゴリ別ログ出力 (`system/dialogue/audio/save/state/ui`)

### 7.2 2D固定ルール

- 利用可能ノードは `Node2D` 系と `Control` 系に限定する
- `Node3D` / `CharacterBody3D` / `Camera3D` / `PhysicsBody3D` は使用しない
- 会話演出・移動・UIは `CanvasItem` 系で完結させる

### 7.3 シグナル設計

- `npc_selected(npc_id: String, location: String, topic: String)`
- `choice_selected(choice_id: String)`
- `conversation_finished(npc_id: String)`
- `day_finished(day: int)`
- `game_cleared()`
- `game_failed()`

### 7.4 失敗時の振る舞い

- 会話JSON読込失敗:
  - ログ出力後、汎用会話へフォールバック
- 音声ファイル欠損:
  - テキストのみ表示で継続
- セーブ失敗:
  - エラーダイアログ表示、リトライ可能

### 7.5 コード品質ルール

- フォーマッタ (`gdformat`) を導入し、整形結果を常に統一する
- リンター (`gdlint`) を導入し、警告/エラーを残さない
- 主要ロジック (`game_state`, `dialogue_repository`, `dialogue_controller`, `save_service`) は型注釈を優先する
- ただしAutoload解決順で不安定化する箇所は、MVPでは動的呼び出し (`call`) を許容する
- pre-commitで `format/lint/unit` を実行し、失敗時はコミットを中止する
- CIで `format/lint/unit/integration` を実行し、失敗時はマージ不可とする
- 会話JSONは検証ステップを必須にし、不正データを早期検知する

## 8. 非機能要件

| ID | 項目 | 要件 |
|---|---|---|
| NFR-001 | 起動体験 | 起動から60秒以内に初回会話開始可能 |
| NFR-002 | 操作性 | マウスのみで全機能利用可能 |
| NFR-003 | 安定性 | 30分連続プレイで進行不能エラー0件 |
| NFR-004 | 回復性 | 欠損音声/不正会話データでアプリクラッシュしない |
| NFR-005 | 保存 | 正常終了時にセーブ成功率100% (ローカル環境) |
| NFR-006 | 品質保証 | 主要ロジックの最低ユニットテスト項目を全通過 |
| NFR-007 | 静的品質 | `gdformat --check` と `gdlint` を常時通過 |
| NFR-008 | 型安全性 | 主要ロジックスクリプトの型注釈を優先し、必要箇所のみ動的呼び出しを許容 |
| NFR-009 | 事前検証 | pre-commitで format/lint/unit を実行 |
| NFR-010 | CIゲート | push/PRで format/lint/unit/integration を実行し通過必須 |
| NFR-011 | 入力データ品質 | 会話JSONバリデーションを通過したデータのみ採用 |

## 9. テスト要件

### 9.1 機能受け入れテスト

1. 新規開始後、3人NPCが選択可能である
2. 各NPC会話が3ターン以上進行する
3. 音声あり・音声なしの両ケースで会話完走できる
4. Day進行とクリア/失敗判定が正しく発火する
5. セーブ後、再起動して同じ状態へ復帰する

### 9.2 異常系受け入れテスト

1. 音声パス無効でもクラッシュしない
2. 会話JSONの任意キー欠損でも最低限進行する
3. セーブファイル破損時に新規開始へ復帰できる

### 9.3 最低ユニットテスト要件

| UT-ID | 対象 | 観点 |
|---|---|---|
| UT-001 | `game_state` | 効果値加算 |
| UT-002 | `game_state` | 上下限クランプ |
| UT-003 | `game_state` | 日次進行 |
| UT-004 | `game_state` | クリア判定 |
| UT-005 | `game_state` | 失敗判定 |
| UT-006 | `dialogue_repository` | 正常JSON読込 |
| UT-007 | `dialogue_repository` | 欠損データ処理 |
| UT-008 | `dialogue_controller` | ターン進行 |
| UT-009 | `dialogue_controller` | 候補不足フォールバック |
| UT-010 | `save_service` | 保存/復元 |
| UT-011 | `save_service` | 破損JSON処理 |
| UT-012 | `save_service` | `version` 不一致処理 |
| UT-013 | `dialogue_repository` | フィルタ候補一覧の取得 |

### 9.4 テスト完了条件

1. 9.1 と 9.2 の全項目を通過する
2. 9.3 の UT-001 〜 UT-013 を全て通過する
3. テスト結果を `docs/test_reports/` に記録する

### 9.5 静的品質チェック要件

1. フォーマットチェック (`gdformat --check`) が通過する
2. リントチェック (`gdlint`) が通過する
3. 主要ロジックスクリプトの型注釈優先ルールに違反しない
4. 会話JSONバリデーションが通過する
5. CI上で 1〜4 を含む品質ゲートが通過する

## 10. 実装ステータス (2026-02-08)

| 区分 | ID | 状態 | メモ |
|---|---|---|---|
| 機能 | FR-001〜FR-011 | 実装済み | 主要MVP機能は動作確認済み |
| 非機能 | NFR-006, NFR-007, NFR-009, NFR-010, NFR-011 | 実装済み | Unit/Integration/Acceptance + format/lint + pre-commit/CI/JSON検証 |
| 非機能 | NFR-008 | 実装済み | `scripts/` 内の動的 `call` を解消し、型付き呼び出しへ統一 |
| テスト | UT-001〜UT-013 | 実装済み | `tests/unit` で13件通過 |
| テスト | IT-001〜IT-006 | 実装済み | `tests/integration` で6件通過 |
| 受け入れ | 9.1, 9.2 | 実装済み | `tests/acceptance` で7件自動実行 |

## 11. 変更管理

- この仕様書はMVP期間中に更新する
- 仕様変更時は以下を必須で更新:
  - 機能ID
  - 受け入れ基準
  - データバージョン

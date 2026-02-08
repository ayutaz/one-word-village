# ひとこと村 技術調査レポート (Godot 4.6)

- 調査日: 2026-02-08
- 最終更新日: 2026-02-08
- 対象: `one-word-village` (Windows向けGodot 4.6)
- 関連資料: `docs/hitokoto_village_godot46_plan.md`, `docs/hitokoto_village_godot46_spec.md`

## 1. 調査目的

- 仕様書の実装可否をGodot 4.6公式仕様で検証する
- MVPで先に固定すべき技術判断を明確化する
- 早期に失敗しやすい点 (保存、音声、外部連携、書き出し) を潰す

## 2. 現在のプロジェクト前提

`project.godot` から確認した現状:
- `config/features=PackedStringArray("4.6", "Forward Plus")`
- `3d/physics_engine="Jolt Physics"`
- `rendering_device/driver.windows="d3d12"`

解釈:
- Godot 4.6前提の新規プロジェクト設定
- `project.godot` に3D物理設定はあるが、本仕様では3D機能は使用しない
- 実装は `Node2D` + `Control` の完全2D構成で進める

## 3. 調査結果サマリ

| 観点 | 調査結果 | 実装方針 |
|---|---|---|
| バージョン運用 | 開発バージョンはGodot 4.6を固定採用する。 | 4.6前提で実装し、4.5へのバックポートは行わない。 |
| グローバル状態 | Autoloadで常駐ノード/グローバルアクセスが可能。 | `game_state.gd` をAutoload化し、日数・パラメータを一元管理。 |
| ファイル保存 | `res://` はエクスポート後に読み取り専用、`user://` は書き込み可能。 | 会話データは `res://`、セーブは `user://save_01.json` を固定。 |
| HTTP連携 | `HTTPRequest` 1ノードで同時複数リクエストは不可。 | 将来のLLM連携は「逐次送信」か「ノードプール」で設計。MVPは外部APIなし。 |
| 音声終了検知 | `AudioStreamPlayer.finished` は再生完了時に発火 (ループ時は発火しない)。 | 会話進行の次ターン遷移に `finished` を利用。ループ音声は会話用途で禁止。 |
| Windows書き出し | 配布用実行ファイルはコード署名が推奨。PCK埋め込みは更新・配布面で不利。 | MVPは `exe + pck` 分離出力。配布段階で署名検討。 |
| C#対応範囲 | Godot 4系のC#はWeb出力未対応。 | MVP言語はGDScript固定。 |
| 2D固定方針 | 本作の要件は2D UI/2D演出のみで完結可能。 | 3Dノード/3D物理は利用しない。 |

## 4. 詳細調査と設計判断

### 4.1 バージョン戦略

判断:
- 開発主軸はGodot 4.6
- 4.5互換は考慮せず、4.6前提で実装する

理由:
- バージョン条件を固定する方が仕様判断と検証が単純になる
- 追加互換要件を持たないことでMVP開発速度を優先できる

実務ルール:
- 実行環境はGodot 4.6で統一する
- エンジン更新は4.6系パッチ内でのみ検討する

### 4.2 状態管理 (Autoload)

判断:
- `game_state.gd` をAutoloadで登録

理由:
- 画面遷移を跨いで状態を共有する要件が強い
- 会話結果反映、日次遷移、クリア判定を1箇所に集約できる

実務ルール:
- UIノードから直接値を書き換えず、`game_state` API経由で更新
- 変更は関数化 (`apply_turn_effects`, `advance_day` など)

### 4.3 データ入出力 (res:// と user://)

判断:
- 静的会話データ: `res://data/`
- 可変データ (セーブ): `user://`

理由:
- `res://` 読み取り専用制約を踏まえると、ランタイム更新対象を分離するのが安全
- セーブ破損時の再生成導線を作りやすい

実務ルール:
- セーブJSONに `version` を必須化
- ロード失敗時は新規開始へフォールバックしクラッシュを回避

### 4.4 外部API連携 (将来拡張)

判断:
- MVPではHTTP未使用
- 拡張時は `HTTPRequest` の並列制約を前提設計

理由:
- 同時リクエスト制約により、無設計で実装すると詰まりやすい
- MVP段階では固定会話で十分に体験検証可能

実務ルール:
- API化時は `request_queue` を持つ
- タイムアウト/リトライ回数を明示

### 4.5 音声制御

判断:
- 会話音声は非ループ音源のみ
- 進行トリガは `finished` シグナル

理由:
- ループ音源は `finished` 非発火で進行停止リスクがある
- 明確な終端を持つことで会話制御が単純化する

実務ルール:
- `audio == ""` またはロード失敗時は即座に次処理へ進む
- 例外をUI通知しつつゲーム進行を止めない

### 4.6 書き出しと配布

判断:
- Windows配布は `exe + pck` 分離
- 配布段階でコード署名を検討

理由:
- PCK分離は差分更新と運用が容易
- 署名なし実行ファイルは警告表示が出やすい

実務ルール:
- 開発ビルドと配布ビルドで設定を分離
- 配布前にDefender/SmartScreenの実機確認を行う

### 4.7 2D固定方針

判断:
- 画面・演出・進行ロジックを2Dのみで構築する

理由:
- 本作のコアループは会話UI中心であり、3D空間表現を必要としない
- スコープを絞ることで実装・検証コストを抑えられる

実務ルール:
- `Node3D` / `Camera3D` / `PhysicsBody3D` を使用しない
- `Node2D` / `Control` / `CanvasLayer` を標準構成とする

## 5. 技術リスクと対策

| リスク | 影響 | 対策 |
|---|---|---|
| 会話JSONの欠損/壊れ | 会話開始不能 | スキーマ検証 + 汎用会話フォールバック |
| 音声ファイル欠損 | 演出欠落/進行停止 | 音声ロード失敗時はテキストのみ継続 |
| 保存データ破損 | 進行復元不可 | `version` と必須キー検証、破損時の新規開始導線 |
| 将来のAPI遅延 | 体験悪化 | MVPで外部依存除外、拡張時にキュー・タイムアウト導入 |
| 4.6系アップデート差分 | 動作差異 | 利用バージョンを固定し、更新時に回帰確認を実施 |

## 6. 実装前スパイク (推奨)

1. `SP-01` 会話データローダ実験  
   - 目的: 50件程度JSONをロードし、起動時遅延を測る  
   - 合格条件: タイトル表示まで体感遅延なし
2. `SP-02` 音声フォールバック実験  
   - 目的: 欠損音声時でも会話進行が止まらないことを確認  
   - 合格条件: エラー表示後に次ターンへ遷移
3. `SP-03` セーブ破損復旧実験  
   - 目的: 破損JSONを投入したときの復帰挙動確認  
   - 合格条件: クラッシュせず新規開始へ遷移

## 7. 調査結論

- 仕様書で定義したMVPはGodot 4.6で実現可能
- 最大の実装注意点は「ファイルパス運用 (`res://` と `user://`)」「音声終了イベント」「将来HTTP並列制約」
- 初期はオフライン固定データで完成を優先し、外部AI連携は次フェーズに分離する方が成功率が高い

## 8. 実装反映状況 (2026-02-08)

| 項目 | 状態 | 備考 |
|---|---|---|
| 完全2D構成 | 反映済み | 3Dノード/3D物理を未使用で実装 |
| Autoload状態管理 | 反映済み | `GameState`, `SaveService` をAutoload登録 |
| `res://` / `user://` 分離 | 反映済み | 会話データは `res://`, セーブは `user://` |
| 音声フォールバック | 反映済み | 欠損時でも会話進行を継続 |
| ヘッドレステスト | 反映済み | Unit/Integration をCLI実行 |
| Windows export (`exe+pck`) | 反映済み | `export_presets.cfg` + `tools/export_windows.ps1` で確認済み |
| HTTP連携設計 | 未着手 | 次フェーズ (T-018) |

## 9. 参照ソース (一次情報)

- Release policy: https://docs.godotengine.org/en/stable/about/release_policy.html
- Singletons (Autoload): https://docs.godotengine.org/en/stable/tutorials/scripting/singletons_autoload.html
- Data paths (`res://`, `user://`): https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- File system and FileAccess: https://docs.godotengine.org/en/stable/tutorials/io/filesystem.html
- HTTPRequest class: https://docs.godotengine.org/en/stable/classes/class_httprequest.html
- AudioStreamPlayer class: https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html
- Exporting for Windows: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html
- C# platform support: https://docs.godotengine.org/en/stable/tutorials/scripting/c_sharp/c_sharp_platforms.html

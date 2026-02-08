# ひとこと村 企画書 (Godot 4.6 / Windows / 2D)

- 作成日: 2026-02-08
- 最終更新日: 2026-02-08
- 対象エンジン: Godot 4.6 (Windows)
- 参照: `C:\Users\yuta\Desktop\godot46_research_summary.md`

## 1. 企画概要

### 1.1 タイトル
ひとこと村 (Hitokoto Village)

### 1.2 コンセプト
小さな村でNPCに「ひとこと」を投げかけ、返答・感情・噂の広がりを観察する超小規模会話ゲーム。

### 1.3 企画意図
- 既存の会話データ/音声知見を活かして、短期間で完成可能なGodot 4.6向けPoCを作る
- Godotの基礎要素 (Scene, UI, Signal, Audio, Save/Load) を1本で習得する

## 2. ターゲットと提供価値

### 2.1 ターゲット
- 1プレイ5〜15分の軽量体験を好むPCユーザー
- 会話変化やNPC反応を見るのが好きなプレイヤー

### 2.2 提供価値
- 1操作で結果が返る短い対話ループ
- 同じ言葉でもNPCごとに違う反応
- 村全体の空気が少しずつ変わる可視化体験

## 3. ゲームループ

1. 村画面でNPCを選択する
2. 3択の「ひとこと」または話題タグを選ぶ
3. NPCの返答テキスト+音声を再生する
4. 関係値/気分/噂値を更新する
5. 1日の終わりに村の状態サマリーを表示する
6. 翌日へ進む (短期目標達成まで繰り返し)

## 4. システム要件 (MVP)

### 4.1 必須機能
- NPC 3人以上をクリック可能
- 1会話につき3ターン以上を表示可能
- 各ターンの音声再生 (未設定時はテキストのみ)
- 会話メタ情報 (例: 場所/タグ) で最低1種類のフィルタ
- セーブ/ロード (日数、主要パラメータ、会話履歴の要約)

### 4.2 パラメータ
- `relation[npc_id]`: 主人公との親密度
- `mood[npc_id]`: NPC現在気分
- `rumor[topic_id]`: 村内噂の強度
- `village_tone`: 村全体の雰囲気指数

### 4.3 勝敗/到達条件 (PoC)
- 7日以内に `village_tone` を目標値以上にする
- または特定NPCとの `relation` を閾値以上にする

## 5. データ仕様

### 5.1 会話データ (JSON想定)
```json
{
  "npc_id": "baker",
  "location": "square",
  "topic": "weather",
  "turns": [
    {
      "player_line_id": "greet_soft",
      "npc_text": "今日は風が気持ちいいね。",
      "audio": "res://audio/baker/weather_01.ogg",
      "effects": { "relation": 1, "mood": 1, "rumor_weather": 0 }
    }
  ]
}
```

### 5.2 保存データ
- `user://save_01.json` に日数、各パラメータ、履歴要約を保存
- 将来拡張を見据えて `version` フィールドを持たせる

## 6. Godot 4.6 実装方針

### 6.1 採用技術
- 言語: GDScript 2.0
- 表現: 2D専用 (`Node2D`, `Control`, `CanvasLayer`, `Camera2D`)
- UI: `Control` + `PanelContainer` + `RichTextLabel` + `Button`
- 音声: `AudioStreamPlayer2D` (UI通知用途のみ `AudioStreamPlayer` を許容)
- データ読込: `FileAccess` + `JSON`
- 非同期外部連携(任意): `HTTPRequest` (ローカル推論API連携用)

### 6.2 シーン構成案
- `scenes/Main.tscn`: ルート。画面遷移/共通UI管理
- `scenes/Village.tscn`: 村移動とNPC選択
- `scenes/ConversationPanel.tscn`: 会話UI
- `scenes/DayResult.tscn`: 日次サマリー

### 6.3 スクリプト構成案
- `scripts/game_state.gd` (Autoload): 日数、パラメータ、進行状態
- `scripts/dialogue_repository.gd`: JSON会話データ管理
- `scripts/dialogue_controller.gd`: 会話進行と効果適用
- `scripts/audio_controller.gd`: 音声再生/フォールバック
- `scripts/save_service.gd`: 保存/復元

### 6.4 実装上の注意
- 初期はオフライン固定データで成立させる (外部AI依存を後ろ倒し)
- 既存Unity資産は直接流用せず、仕様単位で再実装する
- Windows前提で進める (コンソール展開は対象外)
- 3Dノード/3D物理は使用しない (完全2Dで実装)

## 7. 画面仕様 (MVP)

### 7.1 タイトル
- `はじめる` / `つづき` / `おわる`

### 7.2 村画面
- NPCアイコン表示
- 現在日数、村の雰囲気ゲージ、主要話題タグを表示

### 7.3 会話画面
- NPC名、会話ログ、選択肢3つ
- 音声再生ボタン (自動再生ON/OFF)

### 7.4 日次結果画面
- 変動したパラメータを一覧表示
- 翌日へ進行

## 8. 開発スケジュール (4週間想定)

1. Week 1: 基盤構築
   - シーン遷移、NPC選択、会話UI雛形
2. Week 2: 会話ロジック
   - JSON読込、3ターン進行、効果反映
3. Week 3: 音声/保存
   - 音声再生、保存復元、日次サマリー
4. Week 4: 調整/検証
   - バランス調整、バグ修正、ビルド確認

## 9. 受け入れ基準

1. 起動から60秒以内に最初の会話開始が可能
2. 3人のNPC全員と会話でき、各3ターン以上成立
3. 音声あり/なし両データでエラーなく進行
4. セーブ後、再起動して進行状態を復元できる

## 10. 将来拡張

- ローカルLLM API連携で返答生成を差し替え可能にする
- 噂伝播の可視化マップ
- Live2D/立ち絵アニメ同期
- 実績/周回要素の追加

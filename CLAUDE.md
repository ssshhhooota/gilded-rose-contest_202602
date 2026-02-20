# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

GildedRose Refactoring Kata（Emily Bache版）のRuby実装をリファクタリングするコンテスト。
`gilded_rose.rb` の深くネストした条件分岐を、振る舞いを変えずにクリーンなコードへ書き換える。

## コマンド

```bash
# スコア確認（リファクタリングの進捗確認に使用）
docker compose run --rm score

# テスト実行のみ
docker compose run --rm test

# RuboCop（lint）のみ
docker compose run --rm lint

# ベースライン計測（リファクタリング前の基準値）
docker compose run --rm baseline

# Docker未使用の場合
bundle exec rspec              # 全テスト実行
bundle exec rspec gilded_rose_spec.rb  # 自作テストのみ
bundle exec rubocop            # lint
```

## 変更禁止ファイル

以下のファイルは絶対に変更しないこと：
- `golden_master_spec.rb` — 正当性チェック用ゲートspec（失敗すると20点が0点）
- `score.rb` — スコアリングスクリプト
- `Dockerfile`, `docker-compose.yml`, `Gemfile`

## 変更対象ファイル

- `gilded_rose.rb` — リファクタリング対象（`GildedRose` クラスと `Item` クラス）
- `gilded_rose_spec.rb` — テストを充実させる（初期状態は "fixme" テスト1つのみ）
- 新規 `.rb` ファイルの追加可（クラス分割等）
- `spec/` ディレクトリへのテスト追加、ルート直下の `*_spec.rb` 追加も可

## アーキテクチャ

### 現在のコード構成（フラット構成）

- `gilded_rose.rb`: `GildedRose#update_quality` が全アイテムの品質更新ロジックを1メソッドに持つ。`Item` クラスは `name`, `sell_in`, `quality` の単純なデータホルダー
- `golden_master_spec.rb`: 30日シミュレーション含む網羅的テスト。リファクタリング後もこれが全パスすることがゲート条件

### アイテム種別と品質更新ルール

| アイテム | sell_in | quality |
|---------|---------|---------|
| 通常アイテム | 毎日-1 | 毎日-1、期限切れ後は-2（下限0） |
| Aged Brie | 毎日-1 | 毎日+1、期限切れ後は+2（上限50） |
| Sulfuras, Hand of Ragnaros | 変化なし | 変化なし（常に80） |
| Backstage passes to a TAFKAL80ETC concert | 毎日-1 | 11日以上前: +1、10日以下: +2、5日以下: +3、期限切れ後: 0（上限50） |
| Conjured Mana Cake | 毎日-1 | 通常アイテムと同じ動作（現コードでは特別扱いなし） |

## スコアリング（100点満点）

- **コード品質 40点**: RuboCop offense数(15点)、Flog複雑度(15点)、Flay重複(10点)
- **テスト 30点**: 全パス(10点)、カバレッジ(10点)、テストケース数(10点、20件で満点)
- **正当性 20点**: `golden_master_spec.rb` が全パスすること（ゲート条件：1つでも失敗で0点）
- **AI活用度 10点**: 設定ファイルの存在(4点)と内容の充実度(6点、80語以上で満点)

### 品質目標値

- RuboCop: 0 offenses（ベースライン: 37）
- Flog: ≤30.0（ベースライン: 104.4）
- Flay: 0（ベースライン: 96）
- テストカバレッジ: 100%
- テストケース数: ≥20

## コミット後の自動アクション

gitコミットを作成した後、必ず `docker compose run --rm score` を実行してスコアを確認すること。

## リファクタリング戦略

1. テストを先に書いてから（`gilded_rose_spec.rb`）リファクタリングする
2. `golden_master_spec.rb` をこまめに実行して振る舞いが壊れていないか確認する
3. コード品質スキャン対象は `lib/` または `src/` ディレクトリがあればそちら、なければルート直下の `.rb` ファイル（`score.rb`, `*_spec.rb`, `*_test.rb` 等を除く）
4. `Item` クラスの `attr_accessor` は変更不可（外部から使用される前提）

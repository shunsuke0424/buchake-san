# ぶっちゃけさん

友達同士でお互いの印象を匿名で投票し合い、「周りから自分がどう見られているか」を
グラフで確認できる Web アプリです。

- グループを作って招待リンクを配る
- メンバーごとに、質問（例：「努力型か天才型か」）の選択肢を選んで投票する
- 「ぶっちゃけ好き」を1人にだけ送れる
- 結果ページで、自分に集まった票の割合を円グラフで見る

## 技術構成

| | |
| --- | --- |
| 言語 / FW | Ruby 3.1.6 / Rails 7.0 |
| DB | MySQL 5.7 |
| フロント | Sprockets + Bootstrap 5 + jQuery(jquery_ujs) + Chartkick |
| テスト | minitest |

## セットアップ（docker compose）

```bash
docker compose build
docker compose up -d
docker compose run --rm web bin/rails db:create db:migrate db:seed
```

http://localhost:3000 で起動します。

seed で開発用のユーザーとグループが作られます。パスワードは全員 `password`
（`SEED_PASSWORD` で変更可）。`管理者さん` でログインすると `/admin/users` を開けます。

## セットアップ（ローカルの MySQL を使う場合）

DB の接続先は環境変数で上書きできます（既定は docker compose 用の `host: db`）。

```bash
bundle install
DATABASE_HOST=127.0.0.1 DATABASE_USERNAME=root DATABASE_PASSWORD= bin/rails db:create db:migrate db:seed
DATABASE_HOST=127.0.0.1 DATABASE_USERNAME=root DATABASE_PASSWORD= bin/rails s
```

| 環境変数 | 既定値 | 用途 |
| --- | --- | --- |
| `DATABASE_HOST` | `db` | DB のホスト |
| `DATABASE_USERNAME` | `root`（production は `app`） | DB のユーザー |
| `DATABASE_PASSWORD` | 空 | DB のパスワード |
| `APP_DATABASE_PASSWORD` | — | production の DB パスワード |
| `SEED_PASSWORD` | `password` | seed で作る開発用ユーザーのパスワード |

## テスト

```bash
docker compose run --rm web bin/rails test
# または
DATABASE_HOST=127.0.0.1 bin/rails test
```

## 主な画面と URL

| URL | 内容 |
| --- | --- |
| `/` | サービス紹介 |
| `/signup` `/login` | 新規登録 / ログイン |
| `/account` | 自分のアカウント情報 |
| `/groups` | 参加中のグループ一覧 |
| `/groups/:token` | グループの部屋（メンバー一覧） |
| `/groups/join` | グループIDを入力して参加 |
| `/invite/:token` | 招待リンク（未ログインでも開ける） |
| `/users/:id` | その人にぶっちゃける（投票する） |
| `/users/:id/report` | その人の結果ページ |
| `/admin/users` | 管理画面（管理者のみ） |

## 開発上のルール

コードを触る前に [CLAUDE.md](./CLAUDE.md) を読んでください。ドメイン用語（特に `Keyword` が
「選択肢」を指すこと）と、投票者を必ず `current_user` から取る決まりを書いています。

# ぶっちゃけさん

友達同士でお互いの印象を匿名投票し合う Web アプリ。
Ruby on Rails 7.0 / Ruby 3.1.6 / MySQL 5.7（開発は docker compose）。

## サービスの流れ

1. 新規登録 → グループを作成すると招待リンク `https://<host>/invite/<token>` が発行される
2. リンクを受け取った人が新規登録 or ログインして参加
3. グループの部屋からメンバーを選び、質問ごとに選択肢を選んで「ぶっちゃける」（＝投票）
4. 「ぶっちゃけ好き」を1人にだけ送れる
5. 結果ページで、自分がどう思われているかを選択肢ごとの割合で見る

## ドメイン用語

コードを読むときに一番つまずくのがここ。

| 語 | 意味 |
| --- | --- |
| **Keyword** | **1件 = 1つの「選択肢」**。モデル名に反してキーワードではない。`question`（質問文）と `option`（選択肢）を持ち、同じ `question` を持つ複数行でひとつの質問になる |
| **question** | 質問文の文字列。専用テーブルは無く `keywords.question` に重複して入っている |
| **option** | 選択肢の文字列（「努力型」「天才型」など） |
| **Vote** | 「`voter` が `voted` に対して選択肢 `keyword` を選んだ」1票 |
| **Like** | 「ぶっちゃけ好き」。`liker` → `liked`。1人が同時に送れるのは1件だけ |
| **Group / Membership** | グループと所属。URL では `groups.id` ではなく `groups.id_token` を使う（`Group#to_param`） |
| **disabled** | 退会フラグ。退会は論理削除で、投票データは他人の集計のために残す |
| **ImpressionReport** | 結果ページの集計を担う PORO（ActiveRecord ではない） |

質問マスタは `db/data/keywords.csv`。`rails db:seed` で投入する（何度実行しても重複しない）。

## ディレクトリの読み方

```
app/models/
  user.rb                 認可判定 (report_visible_to? / votable_by?) もここ
  group.rb                招待トークン発行・参加判定
  keyword.rb              質問と選択肢のまとめ方
  vote.rb / like.rb       投票・いいねのルール
  impression_report.rb    結果ページ用の集計（PORO）
app/controllers/
  application_controller.rb  current_user / log_in / require_login / require_guest
  sessions_controller.rb     ログイン・ログアウト
  users_controller.rb        新規登録と「他人に投票するページ」
  accounts_controller.rb     自分のアカウント（URL に id を含まない）
  reports_controller.rb      結果ページ
  votes_controller.rb        投票の登録/取消（js.erb）
  likes_controller.rb        ぶっちゃけ好きの登録/取消（js.erb）
  groups_controller.rb       グループ一覧・作成・部屋
  group_memberships_controller.rb  ログイン済みユーザーの参加
  invitations_controller.rb  未ログインからの招待リンク導線
  admin/                     管理画面（Admin::BaseController を継承すると管理者専用になる）
```

## 守ってほしい約束

- **投票者・いいねの送り主は必ず `current_user`。** URL やパラメータから受け取らない（なりすまし防止）。
- **認可の判定はモデルに置く。** `User#report_visible_to?` / `User#votable_by?` を使い、コントローラで条件を書き足さない。
- **ビューから ActiveRecord を直接叩かない。** 必要な値はコントローラかモデルのメソッドで用意する。
- **URL はハードコードせず名前付きヘルパーを使う。** 例外は招待リンクの形（`/invite/:token`）で、これは外部に共有済みなので変えないこと。
- **`/invite/:token` の URL 形式は変更しない。**
- **Ajax のボタン差し替えは partial を共有する。** `app/views/votes/_button.html.erb` と `app/views/likes/_button.html.erb` を初回描画と `*.js.erb` の両方から使う。DOM id は `ApplicationHelper#vote_button_id` / `#like_button_id` 経由で決める。
- **jQuery + jquery_ujs 前提。** `link_to ..., method: :delete, remote: true` が動くのは jquery_ujs のおかげ。Turbo は入れていない（入れると `method:` が効かなくなる）。
- 退会（`disabled`）した利用者は `User.active` から外れる。一覧やログインでは必ず `active` を通す。

## 開発コマンド

```bash
docker compose up            # http://localhost:3000
docker compose run --rm web bin/rails db:create db:migrate db:seed
docker compose run --rm web bin/rails test
```

docker を使わずローカルの MySQL に繋ぐ場合は環境変数で上書きする。

```bash
DATABASE_HOST=127.0.0.1 DATABASE_USERNAME=root DATABASE_PASSWORD= bin/rails s
```

seed で作る開発用アカウントは全員パスワード `password`（`SEED_PASSWORD` で変更可）。
`管理者さん` が管理者権限を持つ。

## テスト

minitest。`test/models` にモデルと集計ロジック、`test/integration` に画面をまたぐ流れと認可。

```bash
bin/rails test                                  # 全部
bin/rails test test/integration/voting_flow_test.rb
```

認可まわり（誰が誰の結果を見られるか、誰が投票できるか）は
`test/integration/report_access_test.rb` と `voting_flow_test.rb` が仕様書代わり。
振る舞いを変えるときはここを先に読むこと。

## 既知の宿題

- `Keyword` という名前が実態（選択肢）と合っていない。`Choice` などへのリネームが望ましいが、
  テーブル名・CSV・ビューに波及するため未実施。
- 1つの質問に対して複数の選択肢を同時に選べる（「努力型」と「天才型」の両方に投票できる）。
  意図的かどうか未確認。
- 日本語ロケール（`config/locales/ja.yml`）が無く、バリデーションの文言はモデル側にベタ書き。

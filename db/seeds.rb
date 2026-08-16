require "csv"

# --- 質問マスタ（本番でも必要なデータ） ------------------------------------
# db/data/keywords.csv の1行が1つの「選択肢」。同じ question を持つ行がまとまって
# ひとつの質問になる。何度実行しても増えないよう find_or_create_by で入れる。
CSV.foreach(Rails.root.join("db/data/keywords.csv"), headers: true) do |row|
  Keyword.find_or_create_by!(question: row["question"], option: row["option"])
end
puts "keywords: #{Keyword.count}件"

# --- 開発用のダミーデータ ---------------------------------------------------
# 本番では作らない。パスワードは全員共通で SEED_PASSWORD（既定 "password"）。
if Rails.env.development?
  password = ENV.fetch("SEED_PASSWORD", "password")

  demo_users = %w[あかりさん いつきさん うみさん えいたさん おとはさん].map do |name|
    User.find_or_create_by!(name: name) do |user|
      user.password = password
    end
  end

  admin = User.find_or_create_by!(name: "管理者さん") do |user|
    user.password = password
    user.admin = true
  end

  group = Group.find_or_create_by!(name: "デモグループ")
  (demo_users + [admin]).each { |user| group.add_member(user) }

  # 集計画面を確認できるよう、あかりさんに対する投票を適当に入れておく
  target = demo_users.first
  Keyword.grouped_by_question.each_value.with_index do |keywords, index|
    voters = demo_users[1..] + [admin]
    voters.each_with_index do |voter, voter_index|
      keyword = keywords[(index + voter_index) % keywords.size]
      Vote.find_or_create_by!(voter: voter, voted: target, keyword: keyword)
    end
  end

  puts "users: #{User.count}件 / groups: #{Group.count}件 / votes: #{Vote.count}件"
  puts "ログイン: 「#{target.name}」または「#{admin.name}」/ パスワード: #{password}"
end

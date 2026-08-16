# 「一意であることを前提にしたコード」があるのに DB 側の制約が無い箇所を埋める。
#   - users.name       : ログインは name で引いているので重複すると別人でログインできてしまう
#   - groups.id_token  : 招待リンクの識別子。衝突するとグループが取り違えられる
# あわせて、presence バリデーションがある外部キーに NOT NULL を付ける。
class AddMissingConstraints < ActiveRecord::Migration[7.0]
  def up
    duplicated_names = select_values(
      "SELECT name FROM users GROUP BY name HAVING COUNT(*) > 1"
    )
    if duplicated_names.any?
      raise ActiveRecord::IrreversibleMigration, <<~MSG
        users.name に重複があるため一意インデックスを張れません。
        先に重複を解消してください: #{duplicated_names.join(', ')}
      MSG
    end

    change_column_null :users, :disabled, false, false
    change_column_null :users, :admin, false, false
    change_column_default :users, :disabled, from: false, to: false
    add_index :users, :name, unique: true

    add_index :groups, :id_token, unique: true

    change_column_null :votes, :voter_id, false
    change_column_null :votes, :voted_id, false
    change_column_null :votes, :keyword_id, false
    change_column_null :likes, :liker_id, false
    change_column_null :likes, :liked_id, false
    change_column_null :keywords, :question, false
  end

  def down
    remove_index :users, :name
    remove_index :groups, :id_token
    change_column_null :users, :disabled, true
    change_column_null :users, :admin, true
    change_column_null :votes, :voter_id, true
    change_column_null :votes, :voted_id, true
    change_column_null :votes, :keyword_id, true
    change_column_null :likes, :liker_id, true
    change_column_null :likes, :liked_id, true
    change_column_null :keywords, :question, true
  end
end

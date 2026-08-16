# questions / elects / user_keywords は「グループごとの質問」を作ろうとした
# 作りかけのテーブルで、アプリのどこからも参照されないまま残っていた。
# モデル定義も外部キーの指定が壊れており、読む側を混乱させるだけなので削除する。
class DropUnusedTables < ActiveRecord::Migration[7.0]
  def up
    drop_table :elects
    drop_table :questions
    drop_table :user_keywords
  end

  def down
    create_table :questions do |t|
      t.string :content, null: false
      t.bigint :group_id
      t.timestamps
      t.index :group_id
    end

    create_table :elects do |t|
      t.bigint :elector_id
      t.bigint :elected_id
      t.bigint :question_id
      t.timestamps
      t.index :elector_id
      t.index :elected_id
      t.index :question_id
      t.index %i[elector_id elected_id question_id], unique: true
    end

    create_table :user_keywords do |t|
      t.bigint :user_id, null: false
      t.bigint :keyword_id
      t.timestamps
      t.index :user_id
      t.index :keyword_id
      t.index %i[user_id keyword_id], unique: true
    end

    add_foreign_key :elects, :questions
    add_foreign_key :elects, :users, column: :elected_id
    add_foreign_key :elects, :users, column: :elector_id
    add_foreign_key :user_keywords, :users
  end
end

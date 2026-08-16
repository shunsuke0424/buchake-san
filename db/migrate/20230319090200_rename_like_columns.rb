# likes のカラム名 like_user_id / liked_user_id は1文字しか違わず取り違えやすい。
# 実際 User モデルの has_many :likes は source を間違えていた。
# votes の voter_id / voted_id と同じ命名に揃える。
# （MySQL アダプタは rename_column に追随してインデックス名も付け替える）
class RenameLikeColumns < ActiveRecord::Migration[7.0]
  def change
    rename_column :likes, :like_user_id, :liker_id
    rename_column :likes, :liked_user_id, :liked_id
  end
end

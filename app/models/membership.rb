# 利用者とグループの所属関係（中間テーブル）。
class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :group

  validates :user_id, uniqueness: { scope: :group_id, message: "はすでにこのグループに参加しています" }
end

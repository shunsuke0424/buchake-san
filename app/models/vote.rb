# 「voter が voted に対して、選択肢 keyword を選んだ」という1票。
class Vote < ApplicationRecord
  belongs_to :voter, class_name: "User", inverse_of: :cast_votes
  belongs_to :voted, class_name: "User", inverse_of: :received_votes
  belongs_to :keyword

  validates :voter_id,
            uniqueness: {
              scope: %i[voted_id keyword_id],
              message: "はこの選択肢にすでに投票しています"
            }
  validate :voter_is_not_voted

  scope :for_voted, ->(user) { where(voted_id: user.id) }
  scope :by_voter, ->(user) { where(voter_id: user.id) }

  private

  # 自分自身への投票は成立しない
  def voter_is_not_voted
    return if voter_id.nil? || voted_id.nil?

    errors.add(:voted_id, "は自分自身にはできません") if voter_id == voted_id
  end
end

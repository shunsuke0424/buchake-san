# 「ぶっちゃけ好き」。liker が liked に送る片想い。
# 仕様上、1人が送れるのは同時に1件だけ（画面でも「別の人に片想い中」と出る）。
class Like < ApplicationRecord
  belongs_to :liker, class_name: "User", inverse_of: :given_likes
  belongs_to :liked, class_name: "User", inverse_of: :received_likes

  validates :liker_id, uniqueness: { scope: :liked_id }
  validate :liker_is_not_liked
  validate :liker_has_no_other_like, on: :create

  private

  def liker_is_not_liked
    return if liker_id.nil? || liked_id.nil?

    errors.add(:liked_id, "は自分自身にはできません") if liker_id == liked_id
  end

  def liker_has_no_other_like
    return if liker_id.nil?
    return unless Like.where(liker_id: liker_id).exists?

    errors.add(:base, "ぶっちゃけ好きは1人にしか送れません")
  end
end

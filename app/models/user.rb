# 利用者。退会は物理削除ではなく disabled フラグによる論理削除。
#
# 関連の名前は「自分が動作主か、される側か」で対になっている。
#   cast_votes     : 自分が他人に投じた投票
#   received_votes : 他人から自分に投じられた投票
#   given_like     : 自分が誰かに送った「ぶっちゃけ好き」（1人につき最大1件）
#   received_likes : 自分が受け取った「ぶっちゃけ好き」
class User < ApplicationRecord
  MAX_NAME_LENGTH = 50

  has_secure_password

  has_many :memberships, dependent: :destroy
  has_many :groups, through: :memberships

  has_many :cast_votes, class_name: "Vote", foreign_key: :voter_id, inverse_of: :voter, dependent: :destroy
  has_many :received_votes, class_name: "Vote", foreign_key: :voted_id, inverse_of: :voted, dependent: :destroy

  has_many :given_likes, class_name: "Like", foreign_key: :liker_id, inverse_of: :liker, dependent: :destroy
  has_many :received_likes, class_name: "Like", foreign_key: :liked_id, inverse_of: :liked, dependent: :destroy
  has_many :liked_users, through: :given_likes, source: :liked
  has_many :liking_users, through: :received_likes, source: :liker

  validates :name,
            presence: { message: "は必須項目です" },
            length: { maximum: MAX_NAME_LENGTH },
            uniqueness: { message: "はすでに使われています" }

  # 退会済みを除いた利用者。ログインも一覧も基本はこちらを使う。
  scope :active, -> { where(disabled: false) }

  # ログイン。名前とパスワードが一致した退会前の利用者を返す。合わなければ nil。
  def self.authenticate(name:, password:)
    user = active.find_by(name: name)
    user&.authenticate(password.to_s) || nil
  end

  def admin?
    admin
  end

  # 退会（論理削除）。投票やいいねは統計のため残す。
  def withdraw!
    update!(disabled: true)
  end

  # アカウント画面のサマリー用。同じ相手に複数の選択肢を投じても1人と数える。
  def evaluated_user_count
    cast_votes.distinct.count(:voted_id)
  end

  def evaluator_count
    received_votes.distinct.count(:voter_id)
  end

  def received_like_count
    received_likes.count
  end

  # 「ぶっちゃけ好き」は1人につき1件だけ。まだ誰にも送っていなければ nil。
  def current_like
    given_likes.first
  end

  def likes?(other_user)
    given_likes.exists?(liked_id: other_user.id)
  end

  # 他の誰かに片想い中で、この相手には送れない状態か
  def like_slot_taken_by_someone_other_than?(other_user)
    current_like.present? && current_like.liked_id != other_user.id
  end

  # 同じグループに所属しているか。投票・結果閲覧の可否判定に使う。
  def shares_group_with?(other_user)
    return false if other_user.nil?

    Membership.where(user_id: id)
              .where(group_id: Membership.where(user_id: other_user.id).select(:group_id))
              .exists?
  end

  # この利用者の結果ページを viewer が見てよいか
  def report_visible_to?(viewer)
    return false if viewer.nil?

    viewer.id == id || viewer.admin? || shares_group_with?(viewer)
  end

  # viewer が この利用者に投票してよいか（自分自身には投票できない）
  def votable_by?(viewer)
    return false if viewer.nil?
    return false if viewer.id == id

    viewer.admin? || shares_group_with?(viewer)
  end
end

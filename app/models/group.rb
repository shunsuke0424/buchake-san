# 友達同士のグループ。id_token が招待リンクの識別子で、URL では id の代わりに使う。
class Group < ApplicationRecord
  MAX_NAME_LENGTH = 50
  TOKEN_LENGTH = 16 # SecureRandom.hex の引数（生成される文字列は32文字）

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :active_users, -> { active }, through: :memberships, source: :user

  validates :name, presence: { message: "は必須項目です" }, length: { maximum: MAX_NAME_LENGTH }
  validates :id_token, presence: true, uniqueness: true

  before_validation :assign_id_token, on: :create

  # URL に id ではなく id_token を使う（group_path(group) => /groups/<token>）
  def to_param
    id_token
  end

  # グループ一覧で人数を出すための、group_id => 退会前メンバー数 のハッシュ。
  # 1グループずつ count を呼ぶと N+1 になるのでまとめて引く。
  def self.active_member_counts(groups)
    Membership.where(group_id: groups.map(&:id))
              .joins(:user)
              .merge(User.active)
              .group(:group_id)
              .count
  end

  def member?(user)
    return false if user.nil?

    memberships.exists?(user_id: user.id)
  end

  # 参加させる。すでに参加済みなら false を返して何もしない。
  def add_member(user)
    return false if member?(user)

    memberships.create!(user: user)
    true
  end

  private

  def assign_id_token
    self.id_token ||= SecureRandom.hex(TOKEN_LENGTH)
  end
end

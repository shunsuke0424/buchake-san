# 投票の「選択肢」1件。
#
# 用語に注意: モデル名は Keyword だが、1レコード = 1つの選択肢であって
# キーワードそのものではない。
#   question : 質問文（例「努力型か天才型か」）— 同じ質問文を持つ複数行でひとつの質問を表す
#   option   : その質問に対する選択肢（例「努力型」「天才型」）
#
#   id | question                     | option
#   ---+------------------------------+--------
#    1 | 努力型か天才型か             | 努力型
#    2 | 努力型か天才型か             | 天才型
#
# 質問はマスタデータで、db/data/keywords.csv から db:seed で投入する。
class Keyword < ApplicationRecord
  has_many :votes, dependent: :destroy

  validates :question, presence: true
  validates :option, presence: true, uniqueness: { scope: :question }

  # 画面での並び順。CSV に書いた順（= id 順）に出す。
  scope :in_display_order, -> { order(:id) }

  # 質問文 => その質問の選択肢一覧。並び順は id 順を保つ。
  def self.grouped_by_question
    in_display_order.group_by(&:question)
  end

  # 重複を除いた質問文の一覧（表示順）
  def self.question_texts
    in_display_order.pluck(:question).uniq
  end
end

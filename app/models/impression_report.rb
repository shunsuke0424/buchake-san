# ある利用者が「周りからどう思われているか」の集計結果。
# ActiveRecord ではなくただの PORO。コントローラからは
#   report = ImpressionReport.new(user)
# として使い、ビューは report.question_results を回すだけでよい。
class ImpressionReport
  # 1つの選択肢の集計結果
  Answer = Struct.new(:option, :count, :ratio, keyword_init: true)

  # 1つの質問の集計結果。誰も投票していない質問は answers が空になる。
  QuestionResult = Struct.new(:question, :answers, keyword_init: true) do
    def answered?
      answers.present?
    end

    # Chartkick の pie_chart に渡す { 選択肢 => 割合 }
    def chart_data
      answers.to_h { |answer| [answer.option, answer.ratio] }
    end
  end

  attr_reader :user

  def initialize(user)
    @user = user
  end

  def question_results
    @question_results ||= build_question_results
  end

  # 何人がこの人に投票したか（同じ人が複数の選択肢を選んでも1人と数える）
  def voter_count
    @voter_count ||= user.evaluator_count
  end

  def like_count
    @like_count ||= user.received_like_count
  end

  def any_votes?
    voter_count.positive?
  end

  private

  def build_question_results
    keywords_by_question = Keyword.grouped_by_question
    vote_counts = user.received_votes.group(:keyword_id).count

    Keyword.question_texts.map do |question|
      keywords = keywords_by_question.fetch(question, [])
      total = keywords.sum { |keyword| vote_counts[keyword.id].to_i }

      QuestionResult.new(
        question: question,
        answers: total.zero? ? [] : build_answers(keywords, vote_counts, total)
      )
    end
  end

  # 割合を整数に丸める。単純な切り捨てだと合計が 100% にならないので、
  # 切り捨てた余りを小数部が大きい選択肢から 1% ずつ配り直す（最大剰余方式）。
  def build_answers(keywords, vote_counts, total)
    entries = keywords.map do |keyword|
      count = vote_counts[keyword.id].to_i
      exact = count * 100.0 / total
      { option: keyword.option, count: count, ratio: exact.floor, remainder: exact % 1 }
    end

    leftover = 100 - entries.sum { |entry| entry[:ratio] }
    entries.each_with_index
           .sort_by { |entry, index| [-entry[:remainder], index] }
           .first(leftover)
           .each { |entry, _index| entry[:ratio] += 1 }

    entries.map do |entry|
      Answer.new(option: entry[:option], count: entry[:count], ratio: entry[:ratio])
    end
  end
end

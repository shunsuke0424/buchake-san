require "test_helper"

class ImpressionReportTest < ActiveSupport::TestCase
  setup do
    @alice = users(:alice)
  end

  test "質問はすべて並ぶ。票がない質問は answered? が false" do
    report = ImpressionReport.new(@alice)
    assert_equal Keyword.question_texts, report.question_results.map(&:question)

    q1 = find_result(report, "努力型か天才型か")
    q2 = find_result(report, "動物に例えるなら")
    assert q1.answered?
    assert_not q2.answered?
    assert_empty q2.answers
  end

  test "割合を計算する" do
    # 努力型 1票（fixture） + 天才型 3票 => 25% / 75%
    3.times do |i|
      voter = User.create!(name: "投票者#{i}", password: "password")
      Vote.create!(voter: voter, voted: @alice, keyword: keywords(:q1_genius))
    end

    answers = find_result(ImpressionReport.new(@alice), "努力型か天才型か").answers
    assert_equal({ "努力型" => 25, "天才型" => 75 }, answers.to_h { |a| [a.option, a.ratio] })
    assert_equal({ "努力型" => 1, "天才型" => 3 }, answers.to_h { |a| [a.option, a.count] })
  end

  test "割り切れなくても合計は100%になる" do
    # 3択に1票ずつ。33.33...% を単純に切り捨てると合計99%になってしまう
    %i[q2_dog q2_cat q2_lion].each_with_index do |keyword_name, index|
      voter = User.create!(name: "3択投票者#{index}", password: "password")
      Vote.create!(voter: voter, voted: @alice, keyword: keywords(keyword_name))
    end

    answers = find_result(ImpressionReport.new(@alice), "動物に例えるなら").answers
    assert_equal 100, answers.sum(&:ratio)
  end

  test "chart_data は選択肢と割合のハッシュ" do
    result = find_result(ImpressionReport.new(@alice), "努力型か天才型か")
    assert_equal({ "努力型" => 100, "天才型" => 0 }, result.chart_data)
  end

  test "投票者数といいね数" do
    report = ImpressionReport.new(@alice)
    assert_equal 1, report.voter_count
    assert_equal 1, report.like_count
    assert report.any_votes?
  end

  test "誰にも投票されていない人" do
    report = ImpressionReport.new(users(:carol))
    assert_equal 0, report.voter_count
    assert_not report.any_votes?
    assert report.question_results.none?(&:answered?)
  end

  private

  def find_result(report, question)
    report.question_results.find { |result| result.question == question }
  end
end

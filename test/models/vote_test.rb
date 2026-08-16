require "test_helper"

class VoteTest < ActiveSupport::TestCase
  test "自分自身には投票できない" do
    vote = Vote.new(voter: users(:alice), voted: users(:alice), keyword: keywords(:q1_effort))
    assert_not vote.valid?
    assert_includes vote.errors[:voted_id], "は自分自身にはできません"
  end

  test "同じ相手の同じ選択肢に二重投票できない" do
    duplicate = Vote.new(voter: users(:bob), voted: users(:alice), keyword: keywords(:q1_effort))
    assert_not duplicate.valid?
  end

  test "別の選択肢へは投票できる" do
    vote = Vote.new(voter: users(:bob), voted: users(:alice), keyword: keywords(:q1_genius))
    assert vote.valid?
  end
end

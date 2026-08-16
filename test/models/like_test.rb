require "test_helper"

class LikeTest < ActiveSupport::TestCase
  test "自分自身には送れない" do
    like = Like.new(liker: users(:alice), liked: users(:alice))
    assert_not like.valid?
  end

  test "1人が送れるのは1件だけ" do
    like = Like.new(liker: users(:bob), liked: users(:carol))
    assert_not like.valid?
    assert_includes like.errors[:base], "ぶっちゃけ好きは1人にしか送れません"
  end

  test "まだ送っていない人は送れる" do
    assert Like.new(liker: users(:carol), liked: users(:alice)).valid?
  end

  test "取り消せばまた別の人に送れる" do
    users(:bob).given_likes.destroy_all
    assert Like.new(liker: users(:bob), liked: users(:carol)).valid?
  end
end

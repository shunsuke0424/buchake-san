require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "名前は必須" do
    user = User.new(name: "", password: "password")
    assert_not user.valid?
    assert_includes user.errors[:name], "は必須項目です"
  end

  test "名前は重複できない" do
    user = User.new(name: users(:alice).name, password: "password")
    assert_not user.valid?
    assert_includes user.errors[:name], "はすでに使われています"
  end

  test "authenticate は名前とパスワードが合えば本人を返す" do
    assert_equal users(:alice), User.authenticate(name: users(:alice).name, password: "password")
  end

  test "authenticate はパスワードが違えば nil" do
    assert_nil User.authenticate(name: users(:alice).name, password: "wrong")
  end

  test "authenticate は退会済みなら nil" do
    assert_nil User.authenticate(name: users(:retired).name, password: "password")
  end

  test "authenticate はパスワードが nil でも例外にならない" do
    assert_nil User.authenticate(name: users(:alice).name, password: nil)
  end

  test "withdraw! で論理削除され active から外れる" do
    users(:alice).withdraw!
    assert_not_includes User.active, users(:alice)
  end

  test "shares_group_with? は同じグループのときだけ true" do
    assert users(:alice).shares_group_with?(users(:bob))
    assert_not users(:alice).shares_group_with?(users(:outsider))
    assert_not users(:alice).shares_group_with?(nil)
  end

  test "report_visible_to? は本人・管理者・同じグループのメンバーに限る" do
    alice = users(:alice)
    assert alice.report_visible_to?(alice)
    assert alice.report_visible_to?(users(:bob))
    assert alice.report_visible_to?(users(:admin))
    assert_not alice.report_visible_to?(users(:outsider))
    assert_not alice.report_visible_to?(nil)
  end

  test "votable_by? は自分自身には false" do
    assert_not users(:alice).votable_by?(users(:alice))
    assert users(:alice).votable_by?(users(:bob))
    assert_not users(:alice).votable_by?(users(:outsider))
  end

  test "集計用のカウント" do
    assert_equal 1, users(:alice).evaluator_count
    assert_equal 1, users(:bob).evaluated_user_count
    assert_equal 1, users(:alice).received_like_count
  end

  test "同じ人から複数の選択肢を投票されても評価者は1人と数える" do
    Vote.create!(voter: users(:bob), voted: users(:alice), keyword: keywords(:q2_dog))
    assert_equal 1, users(:alice).evaluator_count
  end

  test "like_slot_taken_by_someone_other_than? は別の人に送っているとき true" do
    bob = users(:bob)
    assert bob.like_slot_taken_by_someone_other_than?(users(:carol))
    assert_not bob.like_slot_taken_by_someone_other_than?(users(:alice))
    assert_not users(:carol).like_slot_taken_by_someone_other_than?(users(:alice))
  end

  test "削除すると投票・いいね・所属も一緒に消える" do
    bob = users(:bob)
    assert_difference ["Vote.count", "Like.count", "Membership.count"], -1 do
      bob.destroy!
    end
  end
end

require "test_helper"

class GroupTest < ActiveSupport::TestCase
  test "作成時に id_token が自動採番される" do
    group = Group.create!(name: "新しいグループ")
    assert_match(/\A[0-9a-f]{32}\z/, group.id_token)
  end

  test "URL には id_token を使う" do
    assert_equal groups(:team).id_token, groups(:team).to_param
  end

  test "名前は必須" do
    group = Group.new(name: "")
    assert_not group.valid?
    assert_includes group.errors[:name], "は必須項目です"
  end

  test "add_member は初回だけ true を返す" do
    group = groups(:other_team)
    assert group.add_member(users(:alice))
    assert_not group.add_member(users(:alice))
    assert group.member?(users(:alice))
  end

  test "active_users は退会者を含まない" do
    groups(:team).add_member(users(:retired))
    assert_not_includes groups(:team).active_users, users(:retired)
    assert_includes groups(:team).users, users(:retired)
  end

  test "active_member_counts は退会者を除いた人数を返す" do
    groups(:team).add_member(users(:retired))
    counts = Group.active_member_counts([groups(:team)])
    assert_equal 4, counts[groups(:team).id]
  end
end

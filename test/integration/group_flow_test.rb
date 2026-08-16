require "test_helper"

class GroupFlowTest < ActionDispatch::IntegrationTest
  test "グループを作ると作成者が参加した状態になる" do
    log_in_as users(:outsider)

    assert_difference ["Group.count", "Membership.count"], 1 do
      post groups_path, params: { group: { name: "新しい部屋" } }
    end

    group = Group.order(:id).last
    assert_redirected_to group_path(group)
    assert group.member?(users(:outsider))
  end

  test "名前が空ならグループは作られない" do
    log_in_as users(:outsider)

    assert_no_difference "Group.count" do
      post groups_path, params: { group: { name: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "トークンを入力して参加できる" do
    log_in_as users(:outsider)

    assert_difference "Membership.count", 1 do
      post join_groups_path, params: { token: groups(:team).id_token }
    end
    assert_redirected_to group_path(groups(:team))
  end

  test "参加済みなら二重には入らない" do
    log_in_as users(:alice)

    assert_no_difference "Membership.count" do
      post join_groups_path, params: { token: groups(:team).id_token }
    end
    assert_redirected_to group_path(groups(:team))
  end

  test "存在しないトークンでは参加できない" do
    log_in_as users(:outsider)

    assert_no_difference "Membership.count" do
      post join_groups_path, params: { token: "存在しない" }
    end
    assert_response :unprocessable_entity
  end

  test "グループの部屋はメンバーしか開けない" do
    log_in_as users(:alice)
    get group_path(groups(:team))
    assert_response :success

    log_in_as users(:outsider)
    get group_path(groups(:team))
    assert_redirected_to join_groups_path(token: groups(:team).id_token)
  end

  test "一覧には自分が参加しているグループだけ出る" do
    log_in_as users(:alice)
    get groups_path
    assert_response :success
    assert_select "body", text: /テストグループ/
    assert_select "body", text: /別のグループ/, count: 0
  end
end

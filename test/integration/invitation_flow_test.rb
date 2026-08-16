require "test_helper"

class InvitationFlowTest < ActionDispatch::IntegrationTest
  setup do
    @token = groups(:team).id_token
  end

  test "招待リンクの URL は変わっていない" do
    assert_equal "/invite/#{@token}", invitation_path(token: @token)
  end

  test "未ログインで招待リンクを開くと案内が出る" do
    get invitation_path(token: @token)
    assert_response :success
  end

  test "存在しないトークンならトップへ戻される" do
    get invitation_path(token: "でたらめ")
    assert_redirected_to root_path
  end

  test "招待から新規登録すると、登録・ログイン・参加が一度に済む" do
    assert_difference ["User.count", "Membership.count"], 1 do
      post invitation_signup_path(token: @token), params: { user: { name: "招待された人", password: "password" } }
    end

    assert_redirected_to group_path(groups(:team))
    assert_equal User.find_by(name: "招待された人").id, session[:user_id]
    assert groups(:team).member?(User.find_by(name: "招待された人"))
  end

  test "招待から新規登録に失敗しても参加は起きない" do
    assert_no_difference ["User.count", "Membership.count"] do
      post invitation_signup_path(token: @token), params: { user: { name: "", password: "password" } }
    end
    assert_response :unprocessable_entity
  end

  test "招待からログインして参加できる" do
    assert_difference "Membership.count", 1 do
      post invitation_login_path(token: @token),
           params: { session: { name: users(:outsider).name, password: "password" } }
    end
    assert_redirected_to group_path(groups(:team))
  end

  test "招待からのログインに失敗しても参加は起きない" do
    assert_no_difference "Membership.count" do
      post invitation_login_path(token: @token),
           params: { session: { name: users(:outsider).name, password: "wrong" } }
    end
    assert_response :unprocessable_entity
    assert_nil session[:user_id]
  end

  test "ログイン済みで招待リンクを開いたら参加フローへ回される" do
    log_in_as users(:outsider)
    get invitation_path(token: @token)
    assert_redirected_to join_groups_path(token: @token)
  end

  test "参加済みで招待リンクを開いたら部屋へ回される" do
    log_in_as users(:alice)
    get invitation_path(token: @token)
    assert_redirected_to group_path(groups(:team))
  end
end

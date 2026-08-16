require "test_helper"

class AuthenticationFlowTest < ActionDispatch::IntegrationTest
  test "新規登録するとログイン状態でアカウント画面に着く" do
    assert_difference "User.count", 1 do
      post signup_path, params: { user: { name: "あたらしい人", password: "password" } }
    end
    assert_redirected_to account_path
    follow_redirect!
    assert_response :success
  end

  test "名前が空なら登録できず再表示される" do
    assert_no_difference "User.count" do
      post signup_path, params: { user: { name: "", password: "password" } }
    end
    assert_response :unprocessable_entity
  end

  test "ログインとログアウト" do
    log_in_as users(:alice)
    assert_redirected_to account_path

    post logout_path
    assert_redirected_to login_path

    get account_path
    assert_redirected_to signup_path
  end

  test "ログイン時にセッションIDが変わる（セッションフィクセーション対策）" do
    get login_path
    before = session.id.to_s
    log_in_as users(:alice)
    assert_not_equal before, session.id.to_s
  end

  test "パスワードが違えばログインできない" do
    post login_path, params: { session: { name: users(:alice).name, password: "wrong" } }
    assert_response :unprocessable_entity
    assert_nil session[:user_id]
  end

  test "退会済みの利用者はログインできない" do
    log_in_as users(:retired)
    assert_response :unprocessable_entity
  end

  test "退会するとログアウトされ、再ログインもできない" do
    log_in_as users(:alice)
    delete account_path
    assert_redirected_to root_path
    assert users(:alice).reload.disabled

    log_in_as users(:alice)
    assert_response :unprocessable_entity
  end

  test "ログイン中に新規登録画面へ行くとアカウント画面へ戻される" do
    log_in_as users(:alice)
    get signup_path
    assert_redirected_to account_path
  end

  test "ログインが必要な画面は未ログインだと弾かれる" do
    [account_path, groups_path, user_path(users(:alice)), user_report_path(users(:alice))].each do |path|
      get path
      assert_redirected_to signup_path, "#{path} が未ログインで開けてしまう"
    end
  end
end

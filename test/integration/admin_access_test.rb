require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  test "管理者は管理画面を開ける" do
    log_in_as users(:admin)
    get admin_users_path
    assert_response :success
  end

  test "一般利用者は開けない" do
    log_in_as users(:alice)
    get admin_users_path
    assert_redirected_to root_path
  end

  test "未ログインでは開けない" do
    get admin_users_path
    assert_redirected_to signup_path
  end

  test "管理者はユーザーを編集できる" do
    log_in_as users(:admin)
    patch admin_user_path(users(:alice)), params: { user: { name: "改名", disabled: "1", admin: "0" } }
    assert_redirected_to admin_users_path

    users(:alice).reload
    assert_equal "改名", users(:alice).name
    assert users(:alice).disabled
  end

  test "管理者はユーザーを削除でき、関連レコードも消える" do
    log_in_as users(:admin)

    assert_difference "User.count", -1 do
      assert_difference ["Vote.count", "Like.count"], -1 do
        delete admin_user_path(users(:bob))
      end
    end
    assert_redirected_to admin_users_path
  end

  test "自分自身は削除できない" do
    log_in_as users(:admin)

    assert_no_difference "User.count" do
      delete admin_user_path(users(:admin))
    end
  end

  test "存在しないユーザーを削除しようとしても落ちない" do
    log_in_as users(:admin)
    delete admin_user_path(id: 0)
    assert_redirected_to admin_users_path
  end

  test "一般利用者は編集も削除もできない" do
    log_in_as users(:alice)

    patch admin_user_path(users(:bob)), params: { user: { admin: "1" } }
    assert_redirected_to root_path
    assert_not users(:bob).reload.admin?

    assert_no_difference "User.count" do
      delete admin_user_path(users(:bob))
    end
  end
end

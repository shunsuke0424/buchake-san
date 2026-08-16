require "test_helper"

class ReportAccessTest < ActionDispatch::IntegrationTest
  test "本人は自分の結果を見られる" do
    log_in_as users(:alice)
    get user_report_path(users(:alice))
    assert_response :success
  end

  test "同じグループのメンバーは見られる" do
    log_in_as users(:bob)
    get user_report_path(users(:alice))
    assert_response :success
  end

  test "管理者は見られる" do
    log_in_as users(:admin)
    get user_report_path(users(:alice))
    assert_response :success
  end

  test "無関係な利用者は見られない" do
    log_in_as users(:outsider)
    get user_report_path(users(:alice))
    assert_redirected_to groups_path
  end

  test "退会済みの利用者の結果は表示されない" do
    log_in_as users(:alice)
    get user_report_path(users(:retired))
    assert_redirected_to groups_path
  end
end

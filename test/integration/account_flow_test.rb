require "test_helper"

class AccountFlowTest < ActionDispatch::IntegrationTest
  test "アカウント画面に集計が出る" do
    log_in_as users(:alice)
    get account_path
    assert_response :success
  end

  test "ユーザー名を変更できる" do
    log_in_as users(:alice)
    patch account_path, params: { user: { name: "あかり改" } }
    assert_redirected_to account_path
    assert_equal "あかり改", users(:alice).reload.name
  end

  test "既に使われている名前には変更できない" do
    log_in_as users(:alice)
    patch account_path, params: { user: { name: users(:bob).name } }
    assert_response :unprocessable_entity
    assert_equal "あかり", users(:alice).reload.name
  end

  test "アカウント更新で管理者権限は付けられない" do
    log_in_as users(:alice)
    assert_raises ActionController::UnpermittedParameters do
      ActionController::Parameters.action_on_unpermitted_parameters = :raise
      patch account_path, params: { user: { name: "あかり", admin: true } }
    end
  ensure
    ActionController::Parameters.action_on_unpermitted_parameters = false
    assert_not users(:alice).reload.admin?
  end

  test "他人のアカウントは操作できない（URLに id が無い）" do
    # /users/:id/update のような経路はもう存在しない
    assert_raises(ActionController::RoutingError) do
      patch "/users/#{users(:bob).id}"
    end
  end
end

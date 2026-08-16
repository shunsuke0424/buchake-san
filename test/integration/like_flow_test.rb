require "test_helper"

class LikeFlowTest < ActionDispatch::IntegrationTest
  test "ぶっちゃけ好きを送って取り消せる" do
    log_in_as users(:carol)

    assert_difference "Like.count", 1 do
      post user_like_path(users(:alice)), xhr: true
    end
    assert_response :success

    assert_difference "Like.count", -1 do
      delete user_like_path(users(:alice)), xhr: true
    end
    assert_response :success
  end

  test "2人目には送れない" do
    log_in_as users(:bob) # fixture で alice に送信済み

    assert_no_difference "Like.count" do
      post user_like_path(users(:carol)), xhr: true
    end
    assert_response :success
  end

  test "同じグループでない相手には送れない" do
    log_in_as users(:outsider)

    assert_no_difference "Like.count" do
      post user_like_path(users(:alice)), xhr: true
    end
    assert_response :not_found
  end

  test "未ログインでは送れない" do
    assert_no_difference "Like.count" do
      post user_like_path(users(:alice)), xhr: true
    end
  end
end

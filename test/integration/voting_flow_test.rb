require "test_helper"

class VotingFlowTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @carol = users(:carol)
  end

  test "投票して取り消せる" do
    log_in_as @carol

    assert_difference "Vote.count", 1 do
      post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
    assert_response :success
    assert Vote.exists?(voter: @carol, voted: @alice, keyword: keywords(:q1_effort))

    assert_difference "Vote.count", -1 do
      delete user_vote_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
    assert_response :success
  end

  test "二重投票しても票は増えない" do
    log_in_as @carol
    post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true

    assert_no_difference "Vote.count" do
      post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
  end

  test "投票者はセッションの本人になる（他人になりすませない）" do
    log_in_as @carol
    post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true

    assert_equal @carol, Vote.find_by(voted: @alice, keyword: keywords(:q1_effort), voter: @carol).voter
    assert_not Vote.exists?(voter: users(:bob), voted: @alice, keyword: keywords(:q1_genius))
  end

  test "同じグループでない相手には投票できない" do
    log_in_as users(:outsider)

    assert_no_difference "Vote.count" do
      post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
    assert_response :not_found
  end

  test "自分自身には投票できない" do
    log_in_as @alice

    assert_no_difference "Vote.count" do
      post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
    assert_response :not_found
  end

  test "未ログインでは投票できない" do
    assert_no_difference "Vote.count" do
      post user_votes_path(@alice, keyword_id: keywords(:q1_effort).id), xhr: true
    end
  end

  test "投票ページは同じグループのメンバーにだけ開く" do
    log_in_as @carol
    get user_path(@alice)
    assert_response :success

    log_in_as users(:outsider)
    get user_path(@alice)
    assert_redirected_to groups_path
  end

  test "自分のページを開くと結果ページへ回される" do
    log_in_as @alice
    get user_path(@alice)
    assert_redirected_to user_report_path(@alice)
  end
end

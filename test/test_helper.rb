ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  parallelize(workers: :number_of_processors)

  # test/fixtures/*.yml を全部読み込む
  fixtures :all
end

class ActionDispatch::IntegrationTest
  FIXTURE_PASSWORD = "password".freeze

  # ログイン状態を作る。フォーム経由なのでセッションの張り方もあわせて検証できる。
  # 別の利用者に切り替える場合もあるので、先にログアウトしておく
  # （ログイン中に POST /login すると require_guest で弾かれてしまうため）。
  def log_in_as(user, password: FIXTURE_PASSWORD)
    post logout_path
    post login_path, params: { session: { name: user.name, password: password } }
  end
end

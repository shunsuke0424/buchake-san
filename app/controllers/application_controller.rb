class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?

  private

  # ログイン中の利用者。未ログインまたは退会済みなら nil。
  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.active.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  # セッションを張り直してからログインさせる（セッションフィクセーション対策）
  def log_in(user)
    reset_session
    session[:user_id] = user.id
    @current_user = user
  end

  def log_out
    reset_session
    @current_user = nil
  end

  def require_login
    return if logged_in?

    redirect_to signup_path, notice: "ログインが必要です"
  end

  def require_guest
    return unless logged_in?

    redirect_to account_path, notice: "すでにログインしています"
  end
end

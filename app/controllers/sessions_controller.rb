# ログイン / ログアウト。
class SessionsController < ApplicationController
  before_action :require_guest, only: %i[new create]

  def new
    @name = ""
  end

  def create
    user = User.authenticate(name: session_params[:name], password: session_params[:password])

    if user
      log_in(user)
      redirect_to account_path, notice: "ログインしました"
    else
      @name = session_params[:name]
      @error_message = "ユーザ名またはパスワードが間違っています"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    log_out
    redirect_to login_path, notice: "ログアウトしました"
  end

  private

  # ログインフォームは form_with(scope: :session) で送信される
  def session_params
    params.require(:session).permit(:name, :password)
  end
end

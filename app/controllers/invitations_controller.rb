# 招待リンク /invite/:token からの流入を受ける。
# 未ログインの人が「新規登録して参加」または「ログインして参加」を1画面で完結できるようにする。
# ログイン済みの人は通常の参加フローへ回す。
class InvitationsController < ApplicationController
  before_action :set_group
  before_action :redirect_logged_in_user

  # GET /invite/:token — 新規登録 / ログインの選択画面
  def show; end

  # GET /invite/:token/signup
  def new_signup
    @user = User.new
  end

  # POST /invite/:token/signup
  def create_signup
    @user = User.new(user_params)

    if @user.save
      log_in(@user)
      @group.add_member(@user)
      redirect_to group_path(@group), notice: "ユーザー登録とグループ参加が完了しました"
    else
      render :new_signup, status: :unprocessable_entity
    end
  end

  # GET /invite/:token/login
  def new_login
    @name = ""
  end

  # POST /invite/:token/login
  def create_login
    user = User.authenticate(name: session_params[:name], password: session_params[:password])

    if user.nil?
      @name = session_params[:name]
      @error_message = "ユーザ名またはパスワードが間違っています"
      return render :new_login, status: :unprocessable_entity
    end

    log_in(user)
    @group.add_member(user)
    redirect_to group_path(@group), notice: "グループに参加しました"
  end

  private

  def set_group
    @group = Group.find_by(id_token: params[:token])
    redirect_to root_path, notice: "招待リンクが正しくありません" if @group.nil?
  end

  def redirect_logged_in_user
    return if performed? || !logged_in?

    if @group.member?(current_user)
      redirect_to group_path(@group), notice: "すでに参加しています"
    else
      redirect_to join_groups_path(token: @group.id_token)
    end
  end

  def user_params
    params.require(:user).permit(:name, :password)
  end

  # ログインフォームは form_with(scope: :session) で送信される
  def session_params
    params.require(:session).permit(:name, :password)
  end
end

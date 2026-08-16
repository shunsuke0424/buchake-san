# ログイン中の本人のアカウント画面（旧 /detail）。
# URL に id を含まないので、他人のアカウントを操作される余地がない。
class AccountsController < ApplicationController
  before_action :require_login

  def show
    @user = current_user
    @evaluated_user_count = @user.evaluated_user_count
    @evaluator_count = @user.evaluator_count
    @received_like_count = @user.received_like_count
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    if @user.update(account_params)
      redirect_to account_path, notice: "ユーザー情報を編集しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # 退会（論理削除）。投票やいいねは他の人の集計に使われているため残す。
  def destroy
    current_user.withdraw!
    log_out
    redirect_to root_path, notice: "退会しました"
  end

  private

  def account_params
    params.require(:user).permit(:name)
  end
end

# 新規登録と、他人の投票ページ。
# 自分のアカウント情報は AccountsController、集計結果は ReportsController が担当する。
class UsersController < ApplicationController
  before_action :require_guest, only: %i[new create]
  before_action :require_login, only: %i[show]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      log_in(@user)
      redirect_to account_path, notice: "ユーザー登録が完了しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # 相手にぶっちゃける（投票する）ページ
  def show
    @user = User.active.find_by(id: params[:id])
    return redirect_to(groups_path, notice: "ユーザーが見つかりません") if @user.nil?
    # 自分のページを開いたら結果ページへ回す（自分には投票できないため）
    return redirect_to(user_report_path(current_user)) if @user == current_user

    unless @user.votable_by?(current_user)
      return redirect_to(groups_path, notice: "同じグループのメンバーにだけぶっちゃけられます")
    end

    @keywords_by_question = Keyword.grouped_by_question
    @question_texts = Keyword.question_texts
    @voted_keyword_ids = current_user.cast_votes.where(voted_id: @user.id).pluck(:keyword_id)
  end

  private

  def user_params
    params.require(:user).permit(:name, :password)
  end
end

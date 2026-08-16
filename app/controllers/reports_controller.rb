# 「周りからどう思われているか」の集計結果ページ（旧 users#ranking）。
# 本人・管理者・同じグループのメンバーだけが閲覧できる。
class ReportsController < ApplicationController
  before_action :require_login

  def show
    @user = User.active.find_by(id: params[:user_id])
    return redirect_to(groups_path, notice: "ユーザーが見つかりません") if @user.nil?

    unless @user.report_visible_to?(current_user)
      return redirect_to(groups_path, notice: "このユーザーの結果は閲覧できません")
    end

    @report = ImpressionReport.new(@user)
  end
end

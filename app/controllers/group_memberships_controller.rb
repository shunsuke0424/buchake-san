# グループへの参加。ログイン済みの利用者がトークンを使って参加する導線。
# 未ログインからの招待リンク経由は InvitationsController が担当する。
class GroupMembershipsController < ApplicationController
  before_action :require_login

  # GET /groups/join?token=xxx
  # token があればグループ名を出して確認、なければトークン入力フォームを出す。
  def new
    @token = params[:token].to_s
    @group = Group.find_by(id_token: @token) if @token.present?
    @member_count = @group ? Group.active_member_counts([@group]).values.sum : 0
  end

  # POST /groups/join
  def create
    group = Group.find_by(id_token: params[:token])

    if group.nil?
      @token = params[:token].to_s
      @group = nil
      @member_count = 0
      flash.now[:notice] = "正しいグループIDを入力してください"
      return render :new, status: :unprocessable_entity
    end

    if group.add_member(current_user)
      redirect_to group_path(group), notice: "グループに参加しました"
    else
      redirect_to group_path(group), notice: "すでに参加しています"
    end
  end
end

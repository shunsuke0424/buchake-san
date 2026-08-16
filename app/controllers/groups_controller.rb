# グループの一覧・作成・部屋の表示。参加処理は GroupMembershipsController が担当する。
class GroupsController < ApplicationController
  before_action :require_login

  def index
    @groups = current_user.groups.order(:created_at)
    @member_counts = Group.active_member_counts(@groups)
  end

  def new
    @group = Group.new
  end

  def create
    @group = Group.new(group_params)

    saved = Group.transaction do
      next false unless @group.save

      @group.add_member(current_user)
      true
    end

    if saved
      redirect_to group_path(@group), notice: "グループを作成しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @group = Group.find_by(id_token: params[:id])
    return redirect_to(groups_path, notice: "グループが見つかりません") if @group.nil?

    unless @group.member?(current_user)
      return redirect_to(join_groups_path(token: @group.id_token), notice: "まずグループに参加してください")
    end

    @members = @group.active_users.order(:created_at)
  end

  private

  def group_params
    params.require(:group).permit(:name)
  end
end

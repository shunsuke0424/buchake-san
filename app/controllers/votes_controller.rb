# 投票の登録・取り消し。jquery_ujs の remote: true から呼ばれ、js.erb でボタンだけ差し替える。
#
# 投票者は必ずセッションの current_user。以前は URL の :voter_id を信じていたため、
# 他人になりすまして投票できてしまっていた。
class VotesController < ApplicationController
  before_action :require_login
  before_action :set_target_user
  before_action :set_keyword

  def create
    Vote.create(voter: current_user, voted: @target_user, keyword: @keyword)
    @voted = true
  end

  def destroy
    current_user.cast_votes
                .find_by(voted_id: @target_user.id, keyword_id: @keyword.id)
                &.destroy
    @voted = false
  end

  private

  def set_target_user
    @target_user = User.active.find_by(id: params[:user_id])
    head :not_found if @target_user.nil? || !@target_user.votable_by?(current_user)
  end

  def set_keyword
    return if performed?

    @keyword = Keyword.find_by(id: params[:keyword_id])
    head :not_found if @keyword.nil?
  end
end

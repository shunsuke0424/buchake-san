# 「ぶっちゃけ好き」の登録・取り消し。remote: true から呼ばれ、js.erb でボタンを差し替える。
class LikesController < ApplicationController
  before_action :require_login
  before_action :set_target_user

  def create
    like = Like.new(liker: current_user, liked: @target_user)
    @liked = like.save
    @like_slot_taken = !@liked && current_user.given_likes.reload.any?
  end

  def destroy
    current_user.given_likes.find_by(liked_id: @target_user.id)&.destroy
    current_user.given_likes.reload
    @liked = false
    @like_slot_taken = false
  end

  private

  def set_target_user
    @target_user = User.active.find_by(id: params[:user_id])
    head :not_found if @target_user.nil? || !@target_user.votable_by?(current_user)
  end
end

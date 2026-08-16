# MemberShip / member_ships は Rails の命名規約から外れていて、
# has_many :memberships と書きたくなる側との食い違いがバグの元になる。
class RenameMemberShipsToMemberships < ActiveRecord::Migration[7.0]
  def change
    rename_table :member_ships, :memberships
  end
end

require 'test_helper'

class GamesSessionListTest < ActiveSupport::TestCase
  setup do
    @owner = create_player("owner")
    @player = create_player("player")
    @game_session = create_game_session(owner: @owner)
  end

  test "a player can join a session" do
    membership = GamesSessionList.create(user: @player, game_session: @game_session)

    assert membership.persisted?
    assert_includes @game_session.members, @player
    assert @game_session.member?(@player)
  end

  test "a player cannot join the same session twice" do
    GamesSessionList.create!(user: @player, game_session: @game_session)
    duplicate = GamesSessionList.new(user: @player, game_session: @game_session)

    assert_not duplicate.valid?
  end

  test "member? is false for players who did not join and for visitors" do
    assert_not @game_session.member?(@player)
    assert_not @game_session.member?(nil)
  end

  test "deleting a session removes its memberships" do
    GamesSessionList.create!(user: @player, game_session: @game_session)

    assert_difference("GamesSessionList.count", -1) { @game_session.destroy }
  end
end

require 'test_helper'

class GameSessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @owner = create_player("owner")
    @player = create_player("player")
  end

  test "creating a session also creates its chatroom and adds the creator as a member" do
    game = create_game_session(owner: @owner).game
    sign_in @owner

    assert_difference(["GameSession.count", "Chatroom.count", "GamesSessionList.count"], 1) do
      post game_sessions_path, params: {
        game_session: { game_id: game.id, date: Date.tomorrow, time: "21:00", description: "Ranked night" }
      }
    end
    assert GameSession.last.member?(@owner)
  end

  test "a player who has not joined sees the join button" do
    game_session = create_game_session(owner: @owner)
    Chatroom.create!(game_session: game_session, name: "room")
    sign_in @player

    get game_session_path(game_session)

    assert_response :success
    assert_select "a[href=?][data-method=post]", game_session_membership_path(game_session), text: "Join session"
  end
end

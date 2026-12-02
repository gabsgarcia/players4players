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

  test "the session page shows who created it and links to the game" do
    game_session = create_game_session(owner: @owner)
    Chatroom.create!(game_session: game_session, name: "room")
    sign_in @player

    get game_session_path(game_session)

    assert_select ".session-host", text: /Created by\s+owner/
    assert_select "a.session-game[href=?]", game_path(game_session.game)
  end

  test "the owner can edit a session without changing its game" do
    game_session = create_game_session(owner: @owner)
    sign_in @owner

    patch game_session_path(game_session), params: { game_session: { description: "New plan", game_id: game_session.game_id } }

    assert_redirected_to game_session_path(game_session)
    assert_equal "New plan", game_session.reload.description
  end

  test "other players cannot edit a session" do
    game_session = create_game_session(owner: @owner)
    sign_in @player

    assert_raises(Pundit::NotAuthorizedError) do
      patch game_session_path(game_session), params: { game_session: { description: "Hijacked" } }
    end
  end

  test "the sessions list only shows upcoming sessions" do
    upcoming = create_game_session(owner: @owner)
    past = create_game_session(owner: @owner)
    past.update_columns(date: Date.yesterday)
    sign_in @player

    get game_sessions_path

    assert_select "a[href=?]", game_session_path(upcoming)
    assert_select "a[href=?]", game_session_path(past), count: 0
  end
end

require 'test_helper'

class GamesSessionListsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @owner = create_player("owner")
    @player = create_player("player")
    @game_session = create_game_session(owner: @owner)
  end

  test "visitors must sign in before joining" do
    assert_no_difference("GamesSessionList.count") do
      post game_session_membership_path(@game_session)
    end
    assert_redirected_to new_user_session_path
  end

  test "a signed-in player joins a session" do
    sign_in @player

    assert_difference("GamesSessionList.count", 1) do
      post game_session_membership_path(@game_session)
    end
    assert_redirected_to game_session_path(@game_session)
    assert @game_session.member?(@player)
  end

  test "joining twice does not create a second membership" do
    sign_in @player
    post game_session_membership_path(@game_session)

    assert_no_difference("GamesSessionList.count") do
      post game_session_membership_path(@game_session)
    end
    assert_redirected_to game_session_path(@game_session)
  end

  test "a player leaves a session they joined" do
    GamesSessionList.create!(user: @player, game_session: @game_session)
    sign_in @player

    assert_difference("GamesSessionList.count", -1) do
      delete game_session_membership_path(@game_session)
    end
    assert_not @game_session.member?(@player)
  end

  test "leaving only removes your own membership" do
    GamesSessionList.create!(user: @owner, game_session: @game_session)
    sign_in @player

    assert_no_difference("GamesSessionList.count") do
      delete game_session_membership_path(@game_session)
    end
    assert_redirected_to game_session_path(@game_session)
    assert @game_session.member?(@owner)
  end

  test "my sessions lists only the sessions I joined" do
    other_session = create_game_session(owner: @owner)
    GamesSessionList.create!(user: @player, game_session: @game_session)
    sign_in @player

    get games_session_lists_path

    assert_response :success
    assert_select "a[href=?]", game_session_path(@game_session)
    assert_select "a[href=?]", game_session_path(other_session), count: 0
  end
end

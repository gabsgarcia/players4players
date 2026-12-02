require 'test_helper'

class GamesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @owner = create_player("owner")
    @game_session = create_game_session(owner: @owner)
    @game = @game_session.game
    @game.update!(game_url: "https://www.freetogame.com/open/example", release_date: "2022-10-04")
    sign_in create_player("player")
  end

  test "the game page links to play the game and lists upcoming sessions" do
    get game_path(@game)

    assert_response :success
    assert_select "a[href=?]", "https://www.freetogame.com/open/example", text: /Play for free/
    assert_select "a[href=?]", game_session_path(@game_session)
    assert_select "dd", text: "Oct 04, 2022"
  end

  test "the rating form uses five clickable stars" do
    get game_path(@game)

    assert_select ".star-rating input[type=radio][name=?]", "rating[score]", count: 5
    assert_select ".star-rating label", count: 5
  end

  test "the back button returns to the page the player came from" do
    get game_path(@game), headers: { "HTTP_REFERER" => "http://www.example.com/games_lists/1" }

    assert_select "a.back-link[href=?]", "http://www.example.com/games_lists/1"
  end

  test "the back button falls back to the library when opened directly" do
    get game_path(@game)

    assert_select "a.back-link[href=?]", games_path
  end
end

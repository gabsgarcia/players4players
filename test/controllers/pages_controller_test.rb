require 'test_helper'

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "the home page has a favicon, a description and a share image" do
    get root_path

    assert_response :success
    assert_select "html[lang=en]"
    assert_select "link[rel=icon][href=?]", "/favicon.ico"
    assert_select "meta[name=description][content]"
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/og-image.jpg"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/"
  end

  test "pages name themselves in the title" do
    game = create_game_session(owner: create_player("owner")).game
    sign_in create_player("player")

    get game_path(game)

    assert_select "title", "#{game.name} · Players4Players"
  end
end

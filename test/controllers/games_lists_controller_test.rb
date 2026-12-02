require 'test_helper'

class GamesListsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @player = create_player("player")
    @shooter = create_game_session(owner: @player).game
    @mmorpg = create_game_session(owner: @player).game
    @mmorpg.update!(category: "MMORPG")
    @list = GamesList.create!(user: @player, name: "Weekend", category: "Shooter", games: [@shooter, @mmorpg])
    sign_in @player
  end

  test "editing a list keeps games from other categories selected" do
    get edit_games_list_path(@list)

    assert_response :success
    assert_select "option[selected][value=?]", @mmorpg.id.to_s
    assert_select "option[selected][value=?]", @shooter.id.to_s
  end
end

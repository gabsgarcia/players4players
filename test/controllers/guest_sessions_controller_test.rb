require 'test_helper'

class GuestSessionsControllerTest < ActionDispatch::IntegrationTest
  test "a visitor can explore as a guest without signing up" do
    post guest_session_path

    assert_redirected_to dashboards_path
    follow_redirect!
    assert_response :success
  end

  test "every visitor shares the same guest account" do
    post guest_session_path
    assert_no_difference("User.count") { User.guest }
  end

  test "the guest profile cannot be renamed" do
    post guest_session_path

    post profiles_path, params: { user: { nickname: "renamed" } }

    assert_equal "guest_player", User.guest.nickname
  end

  test "a guest who was sent to log in goes back to the page they wanted" do
    owner = create_player("owner")
    game_session = create_game_session(owner: owner)
    Chatroom.create!(game_session: game_session, name: "room")

    get game_session_path(game_session)
    assert_redirected_to new_user_session_path

    post guest_session_path
    assert_redirected_to game_session_path(game_session)
  end
end

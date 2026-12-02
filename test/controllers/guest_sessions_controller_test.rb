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
end

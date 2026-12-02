ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require 'rails/test_help'

class ActiveSupport::TestCase
  # Run tests in parallel with specified workers
  parallelize(workers: :number_of_processors)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Small builders so each test reads as a story instead of setup noise.
  def create_player(nickname)
    User.create!(
      email: "#{nickname}@example.com",
      password: "password",
      first_name: nickname.capitalize,
      last_name: "Player",
      nickname: nickname,
      age: 25
    )
  end

  def create_game_session(owner:)
    platform = Platform.find_or_create_by!(name: "PC (Windows)")
    game = Game.create!(
      name: "Game #{SecureRandom.hex(3)}",
      summary: "A co-op game",
      category: "Shooter",
      platform: platform
    )
    GameSession.create!(user: owner, game: game, date: Date.tomorrow, time: "20:00", description: "Quick match after work")
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
end

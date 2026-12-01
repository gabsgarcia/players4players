# A player's place in a game session (the join table between users and sessions).
class GamesSessionList < ApplicationRecord
  belongs_to :user
  belongs_to :game_session

  validates :user_id, uniqueness: { scope: :game_session_id, message: "already joined this session" }
end

class GameSession < ApplicationRecord
  belongs_to :user
  belongs_to :game

  has_many :games_session_lists, dependent: :destroy
  has_many :members, through: :games_session_lists, source: :user
  has_one :chatroom, dependent: :destroy

  validates :date, :time, :description, presence: true

  scope :upcoming, -> { where("date >= ?", Date.current).order(:date, :time) }

  def member?(player)
    return false unless player

    games_session_lists.exists?(user: player)
  end
end

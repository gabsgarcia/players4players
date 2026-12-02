class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  has_one_attached :photo

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :games_lists, dependent: :destroy
  has_many :game_sessions, dependent: :destroy
  has_many :messages
  has_many :games_session_lists, dependent: :destroy

  validates :first_name, :last_name, :nickname, :age, presence: true, on: :update

  GUEST_EMAIL = "guest@players4players.dev".freeze

  # Shared demo account used by the "Explore as guest" button.
  def self.guest
    find_or_create_by!(email: GUEST_EMAIL) do |user|
      user.password = SecureRandom.hex(16)
      user.first_name = "Guest"
      user.last_name = "Player"
      user.nickname = "guest_player"
      user.age = 25
    end
  end

  def guest?
    email == GUEST_EMAIL
  end
end

class GamesController < ApplicationController
  # skip_before_action :authenticate_user!, only: %i[index show]

  def index
    if params[:query].present?
      @games = Game.where("name ILIKE ?", "%#{params[:query]}%")
    elsif params[:category].present?
      @games = Game.where("category ILIKE ?", "%#{params[:category]}%")
    else
      @games = Game.all
    end

    # Return JSON if format is JSON
    respond_to do |format|
      format.html
      format.json { render json: @games.select(:id, :name, :category) }
    end
  end

  def show
    @game = Game.find(params[:id])
    authorize @game
    @upcoming_sessions = @game.game_sessions.upcoming.includes(:user).limit(5)
    @game_session = GameSession.new
    authorize @game_session
  end

  private

  def verify_policy_scoped
    return true
  end
end

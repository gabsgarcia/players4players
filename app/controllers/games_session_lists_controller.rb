# Lets a player join and leave game sessions, and list the sessions they joined.
class GamesSessionListsController < ApplicationController
  before_action :set_game_session, only: %i[create destroy]

  def index
    @games_session_lists = policy_scope(GamesSessionList)
                           .joins(:game_session)
                           .merge(GameSession.upcoming)
                           .includes(game_session: %i[game user])
  end

  def create
    @games_session_list = GamesSessionList.new(game_session: @game_session, user: current_user)
    authorize @games_session_list

    if @games_session_list.save
      redirect_to game_session_path(@game_session), notice: "You joined this session. Have fun!"
    else
      redirect_to game_session_path(@game_session), alert: @games_session_list.errors.full_messages.to_sentence
    end
  end

  def destroy
    @games_session_list = @game_session.games_session_lists.find_by(user: current_user)
    if @games_session_list.nil?
      skip_authorization
      return redirect_to game_session_path(@game_session), alert: "You are not in this session."
    end

    authorize @games_session_list
    @games_session_list.destroy
    redirect_to game_session_path(@game_session), notice: "You left this session."
  end

  private

  def set_game_session
    @game_session = GameSession.find(params[:game_session_id])
  end
end

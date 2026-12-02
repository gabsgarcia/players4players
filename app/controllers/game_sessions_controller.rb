class GameSessionsController < ApplicationController
  before_action :set_game_session, only: %i[show edit update destroy]

  def edit; end

  def update
    if @game_session.update(game_session_params)
      redirect_to game_session_path(@game_session), notice: "Session updated."
    else
      render :edit
    end
  end

  def index
    @game_sessions = policy_scope(GameSession).includes(:game, :user).order(:date, :time)
  end


  def show
    set_chatroom
    @message = Message.new
    @members = @game_session.members
  end

  def new
    @game_session = GameSession.new
    authorize @game_session
  end

  def create
    @game_session = GameSession.new(game_session_params)
    @game_session.user = current_user
    authorize @game_session
    if @game_session.save
      # Every session gets its own chatroom, and its creator is its first member
      @chatroom = Chatroom.create(game_session: @game_session, name: "#{@game_session.game.name} #{@game_session.id}")
      @game_session.games_session_lists.create(user: current_user)
      redirect_to game_session_path(@game_session)
    else
      render "new"
    end
  end

  def destroy
    if @game_session.destroy
      redirect_to game_sessions_path
    else
      render "destroy"
    end
  end


  private

  def set_chatroom
    @chatroom = @game_session.chatroom
    authorize @chatroom
  end

  def set_game_session
    @game_session = GameSession.find(params[:id])
    authorize @game_session
  end

  def game_session_params
    params.require(:game_session).permit(:date, :time, :description, :game_id)
  end

end

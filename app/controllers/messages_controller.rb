class MessagesController < ApplicationController

  def new_group
    @conversation = Conversation.new(group: true)
  end


  def create_group
    @conversation = Conversation.new(group: true, name: params[:conversation][:name])
    respond_to do |format|
      if @conversation.save
        Membership.create(user: current_user, conversation: @conversation)
        # Add selected users (comma separated user_ids)
        if params[:conversation][:user_ids].present?
          user_ids = params[:conversation][:user_ids].split(',').map(&:strip).reject(&:blank?).map(&:to_i)
          user_ids.each do |uid|
            Membership.find_or_create_by(user_id: uid, conversation: @conversation)
          end
        end
        format.html { redirect_to messages_path, notice: "Group was successfully created." }
      else
        format.html { render :new_group, status: :unprocessable_entity }
      end
    end
  end

    def form
      @conversation = current_user.conversations.find(params[:id])
      @message = Message.new
      render partial: "messages/popup_form", locals: { conversation: @conversation, message: @message }
    end

  before_action :set_message, only: %i[ edit update destroy ]


  def index
    @conversations = current_user.conversations.order(updated_at: :desc)
  end


  def show
    @conversation = current_user.conversations.find(params[:id])
    @messages = @conversation.messages.order(created_at: :asc)
  end


  def new
    @message = Message.new
  end


  def edit
  end


  def create
    @conversation = current_user.conversations.find(params[:message][:conversation_id])
    @message = @conversation.messages.build(message_params)
    @message.user = current_user

    if @message.save
      MessageNotificationJob.perform_later(@message.id)
      respond_to do |format|
        format.html { redirect_to messages_path, notice: "Message sent." }
        format.turbo_stream { render turbo_stream: turbo_stream.append("chat-popup-messages", partial: "messages/message", locals: { message: @message }) }
        format.js { render partial: "messages/message", locals: { message: @message } }
      end
    else
      @messages = @conversation.messages.order(created_at: :asc)
      respond_to do |format|
        format.html { render :show, status: :unprocessable_entity }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("chat-popup-form", partial: "messages/popup_form", locals: { conversation: @conversation, message: @message }) }
        format.js { render partial: "messages/popup_form", locals: { conversation: @conversation, message: @message } }
      end
    end
  end


  def create_chat
    username = params[:username].to_s.strip
    user = User.find_by(username: username)
    if user.nil? || user == current_user
      flash[:alert] = user.nil? ? "User not found." : "Cannot create chat with yourself."
      @message = Message.new
      render :new, status: :unprocessable_entity and return
    end

    # private conversation between two users
    conversation = Conversation.joins(:memberships)
      .where(group: false)
      .where(memberships: { user_id: [ current_user.id, user.id ] })
      .group("conversations.id")
      .having("COUNT(DISTINCT memberships.user_id) = 2")
      .first

    unless conversation
      conversation = Conversation.create!(group: false)
      Membership.create!(user: current_user, conversation: conversation)
      Membership.create!(user: user, conversation: conversation)
    end

    redirect_to messages_path, notice: "Chat created!"
  end


  def popup
    @conversation = current_user.conversations.find(params[:id])
    @messages = @conversation.messages.order(created_at: :asc)
    render partial: "messages/popup_content", locals: { conversation: @conversation, messages: @messages }
  end


  def update
    respond_to do |format|
      if @message.update(message_params)
        format.html { redirect_to @message, notice: "Message was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @message }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @message.errors, status: :unprocessable_entity }
      end
    end
  end


  def destroy
    @message.destroy!

    respond_to do |format|
      format.html { redirect_to messages_path, notice: "Message was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

    def set_message
      @message = Message.find(params[:id])
    end

 
    def message_params
      params.require(:message).permit(:content, :conversation_id)
    end
end

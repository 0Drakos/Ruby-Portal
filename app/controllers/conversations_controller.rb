class ConversationsController < ApplicationController
  before_action :set_conversation, only: %i[ show edit update destroy add_user leave_group ]
 
  def leave_group
    membership = Membership.find_by(user: current_user, conversation: @conversation)
    if membership
      membership.destroy
      flash[:notice] = "You have left the group."
    else
      flash[:alert] = "You are not a member of this group."
    end
    redirect_to messages_path
  end


  def index
    @conversations = Conversation.all
  end

 
  def show
  end

 
  def new
    @conversation = Conversation.new(group: true)
  end


  def edit
  end

 
  def create
    @conversation = Conversation.new(conversation_params)

    respond_to do |format|
      if @conversation.save
 
        Membership.create(user: current_user, conversation: @conversation)

        if @conversation.group && params[:conversation][:user_ids].present?
          user_ids = params[:conversation][:user_ids].reject(&:blank?).map(&:to_i)
          user_ids.each do |uid|
            Membership.find_or_create_by(user_id: uid, conversation: @conversation)
          end
        end
        format.html { redirect_to messages_path, notice: "Group was successfully created." }
        format.json { render :show, status: :created, location: @conversation }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @conversation.errors, status: :unprocessable_entity }
      end
    end
  end


  def update
    respond_to do |format|
      if @conversation.update(conversation_params)
        format.html { redirect_to @conversation, notice: "Group was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @conversation }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @conversation.errors, status: :unprocessable_entity }
      end
    end
  end


  def destroy
    @conversation.destroy!

    respond_to do |format|
      format.html { redirect_to conversations_path, notice: "Group was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end


  def add_user
    username = params[:username].to_s.strip
    user = User.find_by(username: username)
    if user && !@conversation.users.include?(user)
      Membership.create(user: user, conversation: @conversation)
      flash[:add_user_success] = "User added successfully."
    elsif user
      flash[:add_user_error] = "User is already in the group."
    else
      flash[:add_user_error] = "User not found."
    end
    redirect_to conversation_path(@conversation)
  end

  private

    def set_conversation
      @conversation = Conversation.find(params[:id])
    end


    def conversation_params
      params.require(:conversation).permit(:name, :group, user_ids: [])
    end
end

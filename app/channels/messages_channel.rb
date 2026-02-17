class MessagesChannel < ApplicationCable::Channel
  def subscribed
    current_user.conversations.each do |conversation|
      stream_from "messages_#{conversation.id}"
    end
  end


end

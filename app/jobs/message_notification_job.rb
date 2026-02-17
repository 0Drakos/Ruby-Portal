# broadcasts a notification users 
class MessageNotificationJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    message = Message.find(message_id)
    conversation = message.conversation
    sender_id = message.user_id
    notification_text = "New message in '#{conversation.name.presence || 'Group Chat'}' from #{message.user.username.presence || message.user.email}"
    conversation.users.where.not(id: sender_id).find_each do |user|
      ActionCable.server.broadcast(
        "messages_#{conversation.id}",
        notification: notification_text
      )
    end
  end
end

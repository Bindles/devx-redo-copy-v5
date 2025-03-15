# app/models/conversation.rb
class Conversation < ApplicationRecord
  belongs_to :user1, class_name: "User"
  belongs_to :user2, class_name: "User"

  has_many :messages, dependent: :destroy
  # may not need under
  validates :user1, presence: true
  validates :user2, presence: true

  # Ensure no duplicate conversations between the same users
  validates :user1_id, uniqueness: { scope: :user2_id }

  # Include RecordIdentifier for `dom_id`
  # include ActionView::RecordIdentifier

  after_create_commit do
    # broadcast_append_to :conversations_list, target: "conversations", locals: { conversation: self }
  end
  after_update_commit do
    Rails.logger.info "Broadcasting update for conversation ID: #{self.id}"
    Rails.logger.info "Broadcasting update for conversation ID: #{self.id}"
    # user = Current.account.account_users.find_by(user: Current.user)

    broadcast_replace_to :conversations_list, target: self, locals: { conversation: self, c: self, from_stream: true }
    # Rails.logger.info "Broadcasting update for conversation ID: #{user}"
    # Rails.logger.info "Broadcasting update for conversation ID: #{user}"
    broadcast_update_to :conversations_list, target: "messages_count_for_#{self.id}", html: self.messages.count
    broadcast_update_to :conversations_list, target: "unread1_count_for_#{self.id}", html: self.user1_unread_count
    broadcast_update_to :conversations_list, target: "unread2_count_for_#{self.id}", html: self.user2_unread_count
    # broadcast_update_to :conversations_list, target: "unread2_count_forx_#{self.id}", html: @current_user.id == self.user1.id  ? (self.user1_unread_count) : (self.user2_unread_count)
  end

  after_destroy_commit do
    broadcast_remove_to :conversations_list, target: self
  end

  def belongs_to_user_for(which_user)
    if which_user.class == User
      user1 == which_user ? user1 : user1
    elsif which_user.class == Integer
      user1.id == which_user ? user2 : user2
    else
      puts "User is not a User Object or User ID."
    end
  end

  def other_user_for(which_user)
    if which_user.class == User
      user1 == which_user ? user2 : user1
    elsif which_user.class == Integer
      user1.id == which_user ? user2 : user1
    else
      puts "User is not a User Object or User ID."
    end
  end

  # Increment the unread count for the recipient
  def increment_unread_count_for(user)
    if user == user1
      update!(user2_unread_count: user2_unread_count + 1)
    elsif user == user2
      update!(user1_unread_count: user1_unread_count + 1)
    end
  end

  # Reset unread count for a specific user
  def reset_unread_count_for(user)
    if user == user1
      update!(user1_unread_count: 0)
    elsif user == user2
      update!(user2_unread_count: 0)
    end
  end

  def mark_as_read
    reset_unread_count
  end

  def unread_messages_count
    conversations.where(user1: self).sum(:user1_unread_count) +
      conversations.where(user2: self).sum(:user2_unread_count)
  end

  def self.between(user1, user2)
    where("(user1_id = ? AND user2_id = ?) OR (user1_id = ? AND user2_id = ?)",
          user1.id, user2.id, user2.id, user1.id).first
  end
end

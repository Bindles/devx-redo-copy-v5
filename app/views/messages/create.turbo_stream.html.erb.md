<%= turbo_stream.update :xxxx do %>
  zz + <%= current_user.inspect %> + belongs_to_user_for: <%= @message.conversation.belongs_to_user_for(current_user) %> + urd + <%= @message.conversation.belongs_to_user_for(current_user).unread_messages_count %>
<% end %>

<%= turbo_stream.update :ud_count do %>
  <%= current_user == @message.conversation.user1 ? @message.conversation.user2_unread_count : @message.conversation.user1_unread_count %>
<% end %>

<%= turbo_stream.update :msg_size do %>
  <%= @message.conversation.messages.size %>
<% end %>

<%= turbo_stream.update "msg_size_for_#{@conversation.id}" do %>
  qq + <%= @message.conversation.messages.size %>
<% end %>

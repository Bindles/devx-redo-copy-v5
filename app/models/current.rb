# app/models/current.rb
# app/models/current.rb
class Current < ActiveSupport::CurrentAttributes
  attribute :user

  def user=(user)
    super
  end
end

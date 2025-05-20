class TicketSerializer < ActiveModel::Serializer
  attributes :id, :title, :status, :user_name, :created_at, :updated_at

  def user_name
    "#{object.user.first_name} #{object.user.last_name}".strip
  end
  
end

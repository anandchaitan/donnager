class MessageSerializer < ActiveModel::Serializer
  attributes :id,
             :ticket_id,
             :sender_id,
             :sender_name,
             :receiver_id,
             :receiver_name,
             :message,
             :sender,
             :created_at

  def sender_name
    object.sender&.first_name
  end

  def receiver_name
    object.receiver&.first_name
  end

  def sender
    scope && scope.id == object.sender_id
  end
end

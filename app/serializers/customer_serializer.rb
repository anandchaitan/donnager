class CustomerSerializer < ActiveModel::Serializer
  attributes :id, :full_name, :email, :plan_type, :company_name, :last_activity, :created_at

  def full_name
    object.full_name.presence || [object.first_name, object.last_name].compact.join(' ').strip
  end

  def company_name
    object.company&.name
  end

  def plan_type
    object.active_subscription&.plan&.name
  end

  def last_activity
    object.active_subscription&.created_at
  end

end

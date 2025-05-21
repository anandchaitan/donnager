class PlanSerializer < ActiveModel::Serializer
  attributes :id, :name, :monthly_price, :yearly_price, :credits, :features, :default,
             :stripe_monthly_price_id, :stripe_yearly_price_id, :is_active ,:description

  def is_active
    current_user = instance_options[:current_user]
    active_subscription = current_user&.subscriptions&.find_by(status: 'active')
    active_subscription&.plan_id == object.id
  end
end

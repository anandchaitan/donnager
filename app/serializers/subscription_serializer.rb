# class SubscriptionSerializer < ActiveModel::Serializer
#   attributes :id, :status, :start_date, :end_date, :billing_cycle, :credits_limit,:credits_remaining,:plan_name,:monthly_price ,:yearly_price

#   def credits_remaining
#     object.user.credits_remaining
#   end

#   def plan_name
#     object.plan.name
#   end

#   def monthly_price
#     object.plan.monthly_price
#   end

#   def yearly_price
#     object.plan.yearly_price
#   end
# end


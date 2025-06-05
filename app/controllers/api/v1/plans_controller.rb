class Api::V1::PlansController < ApplicationController
	before_action :authorize_request

	def index
		plans = Plan.order(:created_at)
		active_subscription = @current_user.active_subscription
		active_plan = active_subscription&.plan
	  
		active_plan_data = if active_subscription
		  active_subscription.as_json.merge(
			plan_name: active_plan&.name,
			plan_price: case active_subscription.billing_cycle
						when 'monthly' then active_plan&.monthly_price
						when 'yearly' then active_plan&.yearly_price
						end
		  )
		else
		  nil
		end
	  
		render json: {
		  plans: ActiveModelSerializers::SerializableResource.new(
			plans,
			each_serializer: PlanSerializer,
			current_user: @current_user
		  ),
		  active_plan: active_plan_data,
		  discount: @current_user.discount_percentage,
		  status_code: 200
		}, status: :ok
	  end
	  
	
	def my_plan
		@plan = @current_user.subscriptions
		render json: @plan
	end
end

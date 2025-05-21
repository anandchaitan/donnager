class Api::V1::PlansController < ApplicationController
	before_action :authorize_request

	def index
		plans = Plan.all.order(created_at: :asc)
		render json: {
			plans: ActiveModelSerializers::SerializableResource.new(plans, each_serializer: PlanSerializer, current_user: @current_user),
			status_code: 200
		}, status: :ok
	end
	
	def my_plan
		@plan = @current_user.subscriptions
		render json: @plan
	end
end

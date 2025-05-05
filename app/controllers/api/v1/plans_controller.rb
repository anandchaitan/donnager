class Api::V1::PlansController < ApplicationController
	before_action :authorize_request

	def index
		plans = Plan.all
		render json: { plans: plans, status_code: 200 }, status: :ok
	end

	def my_plan
		@plan = @current_user.subscriptions
		render json: @plan
	end
end

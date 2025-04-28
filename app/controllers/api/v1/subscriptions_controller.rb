class Api::V1::SubscriptionsController < ApplicationController
  before_action :authorize_request
  before_action :find_plan, only: [:create]

  def index
    render json: @current_user.subscriptions.order(start_date: :desc), include: :plan
  end

  def create
    plan = Plan.find(params[:subscription][:plan_id])
    cycle = params[:subscription][:billing_cycle] || "monthly"

    sub = @current_user.subscriptions.create!(
      plan: plan,
      billing_cycle: cycle,
      start_date: Time.current,
      end_date: cycle == "yearly" ? 1.year.from_now : 1.month.from_now,
      credits_remaining: cycle == "yearly" ? plan.credits : plan.credits,
      status: "active"
    )

    @current_user.subscriptions.where.not(id: sub.id).where(status: "active").update_all(status: "expired")

    render json: sub, include: :plan
  end

  private

  def find_plan
    @plan = Plan.find(params[:subscription][:plan_id])
    rescue ActiveRecord::RecordNotFound
    render json: {message: "Plan not found"}, status: :not_found
  end
  
end

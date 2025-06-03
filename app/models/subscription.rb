class Subscription < ApplicationRecord
  belongs_to :user
  belongs_to :plan

  enum :status, { active: "active", expired: "expired" , canceled: "canceled" }
  enum :billing_cycle, { monthly: "monthly", yearly: "yearly" }

  before_create :set_dates_and_credits

  private

  def set_dates_and_credits
    self.start_date ||= Time.current
    self.end_date ||= billing_cycle == "yearly" ? 1.year.from_now : 1.month.from_now
    self.credits_limit ||= plan.credits
  end

end

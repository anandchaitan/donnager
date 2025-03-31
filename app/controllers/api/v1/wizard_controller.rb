module Api
  module V1
    class WizardController < ApplicationController
      before_action :authenticate_user!

      def current_step
        render json: { current_step: current_user.wizard_step }
      end

      def step1
        current_user.update(wizard_step: :step1, company_name: params[:company_name], website: params[:website])
        render json: { message: "Step 1 completed!", next_step: "step2" }, status: :ok
      end

      def step2
        current_user.update(wizard_step: :step2, category: params[:category], industry: params[:industry])
        render json: { message: "Step 2 completed!", next_step: "step3" }, status: :ok
      end

      def step3
        current_user.update(wizard_step: :step3, additional_info: params[:additional_info])
        render json: { message: "Step 3 completed!", next_step: "step4" }, status: :ok
      end

      def step4
        current_user.update(wizard_step: :completed, final_step_data: params[:final_step_data])
        render json: { message: "Wizard completed!", next_step: "dashboard" }, status: :ok
      end
    end
  end
end

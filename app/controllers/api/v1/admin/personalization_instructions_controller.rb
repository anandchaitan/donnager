class Api::V1::Admin::PersonalizationInstructionsController < ApplicationController

  before_action :authorize_request
  before_action :authorize_admin!

  def show
  
    prompts = {
      linkedin: PersonalizationInstruction.where(message_type:'linkedin').first.instructions,
      cold_email: PersonalizationInstruction.where(message_type:'cold_email').first.instructions,
      full_email: PersonalizationInstruction.where(message_type:'full_email').first.instructions
    }
  
    render json: {
      status_code: 200,
      prompts:,
    }, status: :ok
	end
  
  def update
 
    ['linkedin', 'cold_email', 'full_email'].each do |message_type|
      personalization_instruction = PersonalizationInstruction.where(message_type:).first
      personalization_instruction.instructions = params[message_type]
      personalization_instruction.save
    end
 
    render json: {
      status_code: 200,
      message: "Instructions updated successfully."
    }, status: :ok
 
  end


end

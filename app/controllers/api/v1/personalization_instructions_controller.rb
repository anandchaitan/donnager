class Api::V1::PersonalizationInstructionsController < ApplicationController
  def show
    instruction = PersonalizationInstruction.instance
  
    render json: {
      status_code: 200,
      instructions: instruction.instructions
    }, status: :ok
  end  

  def update
    instruction = PersonalizationInstruction.instance
    instruction.instructions = params[:instructions]

    if instruction.save
      render json: {
        status_code: 200,
        message: "Instructions updated successfully."
      }, status: :ok
    else
      render json: {
        status_code: 400,
        errors: instruction.errors.full_messages
      }, status: :bad_request
    end
  end
end

class Api::V1::PersonalizationInstructionsController < ApplicationController
  def show
    instruction = PersonalizationInstruction.instance

    full_prompt = <<~PROMPT
      #{PromptTemplates::PersonalizationPrompt.base}

      #{instruction.instructions.present? ? "Additional User Instructions:\n#{instruction.instructions.strip}" : ''}

      #{PromptTemplates::PersonalizationPrompt.rules}
    PROMPT

    render json: {
      status_code: 200,
      full_prompt: full_prompt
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

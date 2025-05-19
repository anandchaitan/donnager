class Api::V1::Admin::PersonalizationInstructionsController < ApplicationController

  before_action :authorize_request
  before_action :authorize_admin!

  def show
    instruction = PersonalizationInstruction.instance
  
    full_prompt = if instruction.instructions.present?
                    instruction.instructions.strip
                  else
                    <<~PROMPT
                      Please write five variations of a personalized icebreaker per person for my cold outreach.
  
                      - The first variation will be used as an icebreaker in a cold email.
                      - The second variation should be used in a LinkedIn invite (keep this under the 200 character limit).
                      - The next three are personalized icebreakers for follow-up cold emails in the same sequence.
  
                      Use the LinkedIn posts provided (1–5) as the primary source of information for personalizations. If there are no posts, fall back to using headline, about info, education, work history, and achievements.
  
                      Don't include the recipient's name or greeting — just the message.
                      Be succinct, casual, and use a Spartan tone of voice.
  
                      Format your response in JSON as:
                      {
                        "name": "...",
                        "linkedin_url": "...",
                        "personalization_1": "...",
                        "personalization_2": "...",
                        "personalization_3": "...",
                        "personalization_4": "...",
                        "personalization_5": "...",
                        "personalization_6": "..."
                      }
  
                      Important notes:
                      - No emojis or strange characters.
                      - Each personalization should focus on a different insight.
                      - LinkedIn request personalization should NOT be blank.
                      - Always end each message with: "Would love to connect."
                      - Our company is Beaconer. You may optionally reference it in follow-ups but not the first message or LinkedIn personalization.
                    PROMPT
                  end
  
    render json: {
      status_code: 200,
      full_prompt: full_prompt
    }, status: :ok
	end
  
  def update
    instruction = PersonalizationInstruction.instance
    instruction.instructions = params[:instructions].gsub(/\A"|"\Z/, '')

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

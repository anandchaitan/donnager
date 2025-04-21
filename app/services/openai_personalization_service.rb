require 'openai'
require_relative './prompt_templates/personalization_prompt'

class OpenaiPersonalizationService
  def initialize(profile_data)
    @profile_data = profile_data
    @client = OpenAI::Client.new
  end

  def generate_personalizations
    instruction = PersonalizationInstruction.instance
    dynamic_instructions = instruction.instructions.to_s.strip

    full_prompt = <<~PROMPT
      #{PromptTemplates::PersonalizationPrompt.base}

      #{dynamic_instructions.empty? ? '' : "Additional User Instructions:\n#{dynamic_instructions}"}

      #{PromptTemplates::PersonalizationPrompt.rules}
    PROMPT

    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        temperature: 0.7,
        messages: [
          { role: "system", content: "You are a helpful assistant." },
          { role: "user", content: full_prompt },
          { role: "user", content: @profile_data.to_json }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end

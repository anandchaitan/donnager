require 'openai'

class OpenaiPersonalizationService
  def initialize(profile_data)
    @profile_data = profile_data
    @client = OpenAI::Client.new
  end

  def generate_personalization(message_type)
    instruction = PersonalizationInstruction.where(message_type:message_type).first.instructions rescue nil
    return nil unless instruction

    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        temperature: 0.7,
        top_p: 1,
        max_tokens: 500,
        messages: [
          { role: "system", content: "You are a helpful assistant." },
          { role: "user", content: instruction },
          { role: "user", content: @profile_data.to_json }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")&.strip
  rescue => e
    Rails.logger.error "OpenAI Error: #{e.message}"
    nil
  end
end
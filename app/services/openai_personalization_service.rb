require 'openai'

class OpenaiPersonalizationService
  def initialize(profile_data)
    @profile_data = profile_data
    @client = OpenAI::Client.new
  end

  def generate_personalization(message_type)
    
    default_instructions = {
      cold_email: "Write an icebreaker for a cold email. Spartan tone. End with: 'Would love to connect.'",
      linkedin: "Write an icebreaker for a LinkedIn request (under 200 characters). Spartan tone. End with: 'Would love to connect.'",
      full_email: "Write a follow-up cold email message. Different from above. Spartan tone. End with: 'Would love to connect.'"
    }

    instruction = PersonalizationInstruction.where(message_type:message_type).first&.instructions || default_instructions[message_type]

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
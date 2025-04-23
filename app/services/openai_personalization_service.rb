require 'openai'

class OpenaiPersonalizationService
  def initialize(profile_data)
    @profile_data = profile_data
    @client = OpenAI::Client.new
  end

  def generate_personalizations
    prompt = build_prompt
    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        top_p: 1,
        max_tokens: 2000,
        temperature: 0.7,
        messages: [
          { role: "system", content: "You are a helpful assistant." },
          { role: "user", content: prompt },
          { role: "user", content: @profile_data.to_json }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end

  private

  def build_prompt
    instruction = PersonalizationInstruction.instance
    instruction.instructions.to_s.strip
  end
end

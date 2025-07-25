require 'openai'

class OpenaiPersonalizationService
  FIELD_SEQUENCE = %i[
    post_6 post_5 post_4 post_3 post_2 post_1
    experiences
    about
    headline
    skills
    educations
    recommendations
    title
    designation
  ].freeze

  def initialize(lead)
    @lead = lead
    @client = OpenAI::Client.new
  end

  def generate_personalization(message_type)
    default_instructions = {
      cold_email: "Write an icebreaker for a cold email. Spartan tone. End with: 'Would love to connect.'",
      linkedin: "Write an icebreaker for a LinkedIn request (under 200 characters). Spartan tone. End with: 'Would love to connect.'",
      full_email: "Write a follow-up cold email message. Different from above. Spartan tone. End with: 'Would love to connect.'"
    }
    instruction = PersonalizationInstruction.where(message_type:message_type).first&.instructions || default_instructions[message_type]
    variables = @lead.attributes.transform_keys(&:to_s)
    prompt = render_prompt(instruction, variables)
    hit_count = @lead.openai_hits_count || 0
    hit_count += 1
    next_input = next_openai_input(@lead, hit_count)

    if next_input
      profile_data = @lead.attributes.symbolize_keys.except(*FIELD_SEQUENCE)
      field = next_input[:field]
      profile_data = profile_data.merge(field => next_input[:content])
      profile_data[:has_posts] = [:post_1, :post_2, :post_3, :post_4, :post_5].include?(field)

      puts <<~LOG

        ================== OpenAI Personalization Debug ==================

        🔢 HIT COUNT         : #{hit_count}
        🏷️  INPUT FIELD       : #{next_input[:field]}
        📝 INPUT CONTENT     : #{next_input[:content]}

        🧠 PROFILE DATA:
        #{JSON.pretty_generate(profile_data)}

        💬 PROMPT:
        #{prompt}

        ================================================================

      LOG

      response = @client.chat(
        parameters: {
          model: "gpt-4o",
          temperature: 0.7,
          top_p: 1,
          max_tokens: 500,
          messages: [
            { role: "system", content: "You are a helpful assistant." },
            { role: "user",  content: "#{prompt}\n\n🧠 PROFILE DATA:\n#{profile_data.to_json}" }
          ]
        }
      )
      @lead.update!(openai_hits_count: hit_count)
      puts "GPT Response:\n#{response.dig("choices", 0, "message", "content")}"
      response.dig("choices", 0, "message", "content")&.strip
    else
      @lead.update!(openai_hits_count: 0)
      puts "No more data to send to OpenAI."
    end  
  rescue => e
    Rails.logger.error "OpenAI Error: #{e.message}"
    nil
  end

  def render_prompt(template, variables)
    rendered = template.dup
  
    variables.each do |key, value|
      rendered.gsub!("{{#{key}}}", value.to_s)
    end
  
    rendered
  end
  
  def next_openai_input(lead, hit_count)

    available_fields = FIELD_SEQUENCE.select do |field|
      lead.send(field).present?
    end
  
    return nil if hit_count <= 0 || hit_count > available_fields.size
  
    field = available_fields[hit_count - 1] # zero-based index
    value = lead.send(field)
  
    { field: field, content: value }
  end
  

end
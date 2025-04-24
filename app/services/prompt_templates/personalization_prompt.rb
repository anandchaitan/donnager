# frozen_string_literal: true

module PromptTemplates
    class PersonalizationPrompt
      def self.base
        <<~PROMPT
          Please write five variations of a personalized icebreaker per person for my cold outreach.
  
          - The first variation will be used as an icebreaker in a cold email.
          - The second variation should be used in a LinkedIn invite (keep this under the 200 character limit).
          - The next three are personalized icebreakers for follow-up cold emails in the same sequence.
  
          Use the LinkedIn posts provided (1–5) as the primary source of information for personalizations. If there are no posts, fall back to using headline, about info, education, work history, and achievements.
  
          Don't include the recipient's name or greeting — just the message.
          Be succinct, casual, and use a Spartan tone of voice.
        PROMPT
      end
  
      def self.rules
        <<~PROMPT
          Format your response in JSON as:
          {
            "name": "...",
            "linkedin_url": "...",
            "personalization_1": "...",
            "personalization_2": "...",
            "personalization_3": "...",
            "personalization_4": "..."
            "personalization_5": "..."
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
    end
  end
  
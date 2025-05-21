# Seed Industries Only (No Key Problems)
industries_data = [
  { name: "Manufacturing" },
  { name: "Healthcare" },
  { name: "Technology" },
  { name: "Retail" }
]

industries_data.each do |industry_data|
  Industry.find_or_create_by!(name: industry_data[:name])
end

puts "Seeded industries successfully!"


# Seed Personalization Tones (no custom_tones yet)
personalization_tones_data = [
  { name: "Professional" },
  { name: "Casual" },
  { name: "Empathetic" },
  { name: "Persuasive" }
]

personalization_tones_data.each do |tone_data|
  PersonalizationTone.find_or_create_by!(name: tone_data[:name])
end

puts "Seeded personalization tones successfully!"



PersonalizationTone.all.each do |personalization_tone|
  custom_tones = case personalization_tone.name
  when "Professional"
    ["Corporate", "Formal", "Business"]
  when "Casual" 
    ["Friendly", "Relaxed", "Conversational"]
  when "Empathetic"
    ["Caring", "Understanding", "Supportive"] 
  when "Persuasive"
    ["Compelling", "Confident", "Assertive"]
  end

  custom_tones.each do |ct|
    CustomTone.find_or_create_by!(
      name: ct,
      personalization_tone: personalization_tone
    )
  end
end

puts "Seeded custom tones without company"

priority_rankings = [
  { name: 'LinkedIn Profile'},
  { name: 'Certification' },
  { name: 'Recommendation'},
  { name: 'Repost' },
  { name: 'Skills'}
]

priority_rankings.each do |ranking|
  PriorityRanking.find_or_create_by!(name: ranking[:name])
end

puts "Seeded priority rankings"

puts "Creating plans....."

plans = [
  {
    name: "Free",
    monthly_price: 0,
    stripe_monthly_price_id: "",
    stripe_yearly_price_id: "",
    yearly_price: 0,
    credits: 200,
    features: [
      "10 AI emails/day",
      "Basic templates",
      "Single user access",
      "Limited personalization"
    ],
    default: true
  },
  {
    name: "Starter",
    monthly_price: 59,
    yearly_price: 590,
    stripe_monthly_price_id: "price_1RMOs5CMEr6FyDj3HkIFK94u",
    stripe_yearly_price_id: "price_1RMOtKCMEr6FyDj3cG006oKK",
    credits: 10_000,
    features: [
      "50 AI emails/day",
      "Customizable templates",
      "Email scheduling",
      "1 Integration",
      "Performance tracking"
    ]
  },
  {
    name: "Core",
    monthly_price: 99,
    yearly_price: 990,
    credits: 40_000,
    stripe_monthly_price_id: "price_1RMTLDCMEr6FyDj3UFVrnoHY",
    stripe_yearly_price_id: "price_1RMTM2CMEr6FyDj31nNGFhFO",
    features: [
      "200 AI emails/day",
      "Advanced personalization",
      "Automated follow-ups",
      "Multiple integrations",
      "Team (Up to 3)"
    ]
  },
  {
    name: "Pro",
    monthly_price: 199,
    yearly_price: 1990,
    credits: 100_000,
    stripe_monthly_price_id: "price_1RMTN9CMEr6FyDj3LpOOn5aO",
    stripe_yearly_price_id: "price_1RMTMRCMEr6FyDj3FsfWB6zi",
    features: [
      "Custom AI Personalization",
      "Dedicated Account Manager",
      "API Integrations",
      "Security Compliance",
      "Unlimited team members"
    ]
  },
  {
    name: "Enterprise",
    monthly_price: nil,
    yearly_price: nil,
    credits: nil,
    features: [
      "Custom AI models",
      "Dedicated Manager",
      "API & Integrations",
      "Security & Compliance",
      "Unlimited team members"
    ]
  }
]

plans.each do |plan|
  Plan.find_or_create_by!(name: plan[:name]) do |p|
    p.monthly_price = plan[:monthly_price]
    p.yearly_price = plan[:yearly_price]
    p.stripe_monthly_price_id = plan[:stripe_monthly_price_id]
    p.stripe_yearly_price_id = plan[:stripe_yearly_price_id]
    p.credits = plan[:credits]
    p.features = plan[:features]
    p.default = plan[:default] || false
  end
end

puts "Creating Personalization Instruction...."


['linkedin', 'cold_email', 'full_email'].each do |message_type|

  instructions = {
    cold_email: "Write an icebreaker for a cold email. Spartan tone. End with: 'Would love to connect.'",
    linkedin: "Write an icebreaker for a LinkedIn request (under 200 characters). Spartan tone. End with: 'Would love to connect.'",
    full_email: "Write a follow-up cold email message. Different from above. Spartan tone. End with: 'Would love to connect.'"
  }


  PersonalizationInstruction.create(message_type:, instructions: instructions[message_type.to_sym] )

end
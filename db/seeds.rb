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
    credits: 50,
    description: "Best for personal use",
    features: [
      "7 days free trail",
      "20 Personalization credits",
      "100 Contact exports",
      "No integrations",
      "No Customizations",
      "No regenerations",
      "Basic Analytics",
    ],
    default: true
  },
  {
    name: "Starter",
    monthly_price: 59,
    yearly_price: 50,
    stripe_monthly_price_id: "price_1RQnHyCMEr6FyDj3AFesEV3C",
    stripe_yearly_price_id: "price_1RQnJJCMEr6FyDj33iD40srz",
    credits: 2000,
    description: "Essential features for small-scale outreach",
    features: [
      "2000 Personalization credits",
      "1000 Contact exports",
      "CRM integrations",
      "All Customizations",
      "Re-generate intro lines",
      "Performance Tracking",
      "Support"
    ]
  },
  {
    name: "Core",
    monthly_price: 99,
    yearly_price: 84,
    credits: 5000,
    stripe_monthly_price_id: "price_1RQnIGCMEr6FyDj3dXgJxuMd",
    stripe_yearly_price_id: "price_1RQnJYCMEr6FyDj3NNWcSYS5",
    description: "Advanced tools for growing teams and automated campaigns",
    features: [
      "5000 Personalization credits",
      "2000 Contact exports",
      "CRM integrations",
      "All Customizations",
      "Re-generate intro lines",
      "Performance Tracking",
      "API integration",
      "Full scale support",
    ]
  },
  {
    name: "Pro",
    monthly_price: 199,
    yearly_price: 169,
    credits: 10000,
    stripe_monthly_price_id: "price_1RQnJrCMEr6FyDj3u5Etsya5",
    stripe_yearly_price_id: "price_1RQnIXCMEr6FyDj3ZDlBGjtP",
    description: "Advanced tools for growing teams and automated campaigns",
    features: [
      "10000 Personalization credits",
      "5000 Contact exports",
      "CRM integrations",
      "All Customizations",
      "Re-generate intro lines",
      "Performance Tracking",
      "API Integration",
      "Full scale support",
    ]
  },
  {
    name: "Enterprise",
    monthly_price: nil,
    yearly_price: nil,
    credits: nil,
    description: "Custom solutions and premium support for large-scale outreach",
    features: [
      "SSO integration",
      "Dedicated account representative",
      "Security & Compliance",
      "Enterprise support",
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
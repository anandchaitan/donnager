# Seed Industries with Key Problems
industries_data = [
  { name: "Manufacturing", key_problems: ["High production cost", "Supply chain disruptions", "Labor shortage"] },
  { name: "Healthcare", key_problems: ["Patient data security", "Rising operational costs"] },
  { name: "Technology", key_problems: ["Rapid tech evolution", "Data privacy concerns", "Cybersecurity threats", "Talent retention"] },
  { name: "Retail", key_problems: ["Changing consumer preferences", "Inventory management", "Online competition"] }
]

industries_data.each do |industry_data|
  industry = Industry.find_or_create_by!(name: industry_data[:name])
  industry_data[:key_problems].each do |problem|
    industry.key_problems.find_or_create_by!(name: problem)
  end
end

# Seed Personalization Tones with Custom Tones
personalization_tones_data = [
  { name: "Professional", custom_tones: ["Corporate", "Formal"] },
  { name: "Casual", custom_tones: ["Friendly", "Conversational"] },
  { name: "Empathetic", custom_tones: ["Caring", "Supportive"] },
  { name: "Persuasive", custom_tones: ["Convincing", "Assertive"] }
]

personalization_tones_data.each do |tone_data|
  tone = PersonalizationTone.find_or_create_by!(name: tone_data[:name])
  tone_data[:custom_tones].each do |custom_tone|
    tone.custom_tones.find_or_create_by!(name: custom_tone)
  end
end

puts "✅ Seed data inserted successfully!"

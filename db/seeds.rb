# ✅ Seed Industries Only (No Key Problems)
industries_data = [
  { name: "Manufacturing" },
  { name: "Healthcare" },
  { name: "Technology" },
  { name: "Retail" }
]

industries_data.each do |industry_data|
  Industry.find_or_create_by!(name: industry_data[:name])
end

puts "✅ Seeded industries successfully!"


# ✅ Seed Personalization Tones (no custom_tones yet)
personalization_tones_data = [
  { name: "Professional" },
  { name: "Casual" },
  { name: "Empathetic" },
  { name: "Persuasive" }
]

personalization_tones_data.each do |tone_data|
  PersonalizationTone.find_or_create_by!(name: tone_data[:name])
end

puts "✅ Seeded personalization tones successfully!"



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

puts "✅ Seeded custom tones without company"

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

puts "✅ Seeded priority rankings"

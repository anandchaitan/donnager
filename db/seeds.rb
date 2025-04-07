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


# ✅ Seed PersonalizationIntros
(1..7).each do |i|
  PersonalizationIntro.find_or_create_by(count: i) do |intro|
    intro.name = "Intro #{i}"
  end
end

puts "✅ Ensured PersonalizationIntro records exist with counts 1 to 7"


# company = Company.first
# if company.present?
#   personalization_tone = PersonalizationTone.first
#   custom_tone_names = ["Corporate", "Formal", "Friendly", "Conversational"]

#   custom_tone_names.each do |ct|
#     CustomTone.find_or_create_by!(
#       name: ct,
#       personalization_tone: personalization_tone,
#       company: company
#     )
#   end
#   puts "✅ Seeded custom tones for company ID #{company.id}"
# else
#   puts "⚠️ No company found! Skipping custom tones creation."
# end



# # ✅ Seed Priority Rankings for the First Company
# if company.present?
#   priority_rankings = [
#     { name: 'LinkedIn Profile', weightage: 25 },
#     { name: 'Certification', weightage: 20 },
#     { name: 'Recommendation', weightage: 15 },
#     { name: 'Repost', weightage: 10 },
#     { name: 'Skills', weightage: 30 }
#   ]

#   priority_rankings.each do |ranking|
#     PriorityRanking.find_or_create_by!(
#       name: ranking[:name],
#       company: company
#     ) do |pr|
#       pr.weightage = ranking[:weightage]
#     end
#   end

#   puts "✅ Seeded priority rankings for company ID #{company.id}"
# else
#   puts "⚠️ No company found! Skipping priority rankings creation."
# end

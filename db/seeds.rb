# Idempotent seeds — safe to run multiple times

# ── Users ──────────────────────────────────────────────────────────────────
alice = User.find_or_create_by!(email: "asm1@example.com") do |u|
  u.name     = "Alice Morgan"
  u.password = "password"
end

bob = User.find_or_create_by!(email: "asm2@example.com") do |u|
  u.name     = "Bob Chen"
  u.password = "password"
end

carol = User.find_or_create_by!(email: "asm3@example.com") do |u|
  u.name     = "Carol Davis"
  u.password = "password"
end

# ── Contacts ───────────────────────────────────────────────────────────────
# Alice owns 5, Bob owns 3, Carol owns 2
alice_contacts = [
  { name: "Vertex Labs",       email: "info@vertexlabs.io",    phone: "555-0101", company: "Vertex Labs" },
  { name: "Nimbus Analytics",  email: "hello@nimbus.ai",       phone: "555-0102", company: "Nimbus AI" },
  { name: "Orion Pharma",      email: "contact@orionpharma.com", phone: "555-0103", company: "Orion Pharma" },
  { name: "Solstice Biotech",  email: "sales@solstice.bio",    phone: "555-0104", company: "Solstice Biotech" },
  { name: "Crestline Medical", email: "info@crestline.med",    phone: "555-0105", company: "Crestline Medical" },
].map { |attrs| Contact.find_or_create_by!(name: attrs[:name]) { |c| c.assign_attributes(attrs.merge(primary_user: alice)) } }

bob_contacts = [
  { name: "Halcyon Systems",   email: "hello@halcyon.io",      phone: "555-0201", company: "Halcyon Systems" },
  { name: "Peak Diagnostics",  email: "info@peakdiag.com",     phone: "555-0202", company: "Peak Diagnostics" },
  { name: "Summit Genomics",   email: "contact@summitgeno.com", phone: "555-0203", company: "Summit Genomics" },
].map { |attrs| Contact.find_or_create_by!(name: attrs[:name]) { |c| c.assign_attributes(attrs.merge(primary_user: bob)) } }

carol_contacts = [
  { name: "Aurora Devices",    email: "sales@auroradev.com",   phone: "555-0301", company: "Aurora Devices" },
  { name: "Tidal Health",      email: "info@tidalhealth.com",  phone: "555-0302", company: "Tidal Health" },
].map { |attrs| Contact.find_or_create_by!(name: attrs[:name]) { |c| c.assign_attributes(attrs.merge(primary_user: carol)) } }

all_contacts = alice_contacts + bob_contacts + carol_contacts

# ── Helper to upsert a sale ─────────────────────────────────────────────────
def seed_sale(user:, contact:, amount:, sold_on:, description:)
  Sale.find_or_create_by!(user: user, contact: contact, sold_on: sold_on) do |s|
    s.amount      = amount
    s.description = description
  end
end

# ── Sales 2024 ─────────────────────────────────────────────────────────────
# Alice — direct (to her own contacts)
seed_sale(user: alice, contact: alice_contacts[0], amount: 18_000, sold_on: "2024-01-15", description: "Q1 enterprise deal")
seed_sale(user: alice, contact: alice_contacts[1], amount: 9_500,  sold_on: "2024-02-20", description: "Analytics package")
seed_sale(user: alice, contact: alice_contacts[2], amount: 22_000, sold_on: "2024-04-10", description: "Q2 pharma pilot")
seed_sale(user: alice, contact: alice_contacts[3], amount: 11_000, sold_on: "2024-07-05", description: "Q3 biotech renewal")
seed_sale(user: alice, contact: alice_contacts[4], amount: 14_000, sold_on: "2024-10-18", description: "Q4 med expansion")

# Bob — direct (to his own contacts)
seed_sale(user: bob, contact: bob_contacts[0], amount: 16_000, sold_on: "2024-01-22", description: "Systems integration")
seed_sale(user: bob, contact: bob_contacts[1], amount: 8_200,  sold_on: "2024-05-14", description: "Diagnostics kit Q2")
seed_sale(user: bob, contact: bob_contacts[2], amount: 19_500, sold_on: "2024-09-30", description: "Genomics contract Q3")

# Carol — direct
seed_sale(user: carol, contact: carol_contacts[0], amount: 12_000, sold_on: "2024-03-08", description: "Device order Q1")
seed_sale(user: carol, contact: carol_contacts[1], amount: 7_500,  sold_on: "2024-11-25", description: "Health platform Q4")

# Indirect: Bob sells to Alice's contacts → triggers Alice's indirect commission
seed_sale(user: bob, contact: alice_contacts[0], amount: 10_000, sold_on: "2024-02-10", description: "Bob cross-sell Q1")
seed_sale(user: bob, contact: alice_contacts[2], amount: 15_000, sold_on: "2024-06-12", description: "Bob pharma add-on Q2")
seed_sale(user: bob, contact: alice_contacts[4], amount: 8_000,  sold_on: "2024-08-19", description: "Bob med upsell Q3")

# Indirect: Carol sells to Alice's contacts
seed_sale(user: carol, contact: alice_contacts[1], amount: 6_500, sold_on: "2024-11-03", description: "Carol analytics Q4")

# Indirect: Alice sells to Bob's contacts → triggers Bob's indirect commission
seed_sale(user: alice, contact: bob_contacts[0], amount: 9_000,  sold_on: "2024-03-25", description: "Alice cross-sell Q1")
seed_sale(user: alice, contact: bob_contacts[2], amount: 13_000, sold_on: "2024-07-17", description: "Alice genomics Q3")

# ── Sales 2025 ─────────────────────────────────────────────────────────────
seed_sale(user: alice, contact: alice_contacts[0], amount: 21_000, sold_on: "2025-01-08", description: "New year expansion")
seed_sale(user: alice, contact: alice_contacts[2], amount: 17_500, sold_on: "2025-04-22", description: "Pharma Q2 2025")
seed_sale(user: alice, contact: alice_contacts[3], amount: 9_000,  sold_on: "2025-07-11", description: "Biotech Q3 2025")
seed_sale(user: alice, contact: alice_contacts[4], amount: 25_000, sold_on: "2025-10-05", description: "Med large deal Q4")

seed_sale(user: bob, contact: bob_contacts[1], amount: 14_000, sold_on: "2025-02-14", description: "Diagnostics upgrade")
seed_sale(user: bob, contact: bob_contacts[2], amount: 23_000, sold_on: "2025-05-30", description: "Genomics expansion Q2")
seed_sale(user: bob, contact: bob_contacts[0], amount: 18_000, sold_on: "2025-09-12", description: "Systems renewal Q3")

seed_sale(user: carol, contact: carol_contacts[0], amount: 16_000, sold_on: "2025-03-20", description: "Device platform Q1")
seed_sale(user: carol, contact: carol_contacts[1], amount: 11_000, sold_on: "2025-08-07", description: "Health Q3 2025")

# Indirect 2025: Bob/Carol → Alice's contacts
seed_sale(user: bob,   contact: alice_contacts[1], amount: 12_000, sold_on: "2025-01-28", description: "Bob analytics Q1 2025")
seed_sale(user: carol, contact: alice_contacts[3], amount: 8_500,  sold_on: "2025-06-15", description: "Carol biotech Q2 2025")
seed_sale(user: bob,   contact: alice_contacts[0], amount: 19_000, sold_on: "2025-11-10", description: "Bob vertex Q4 2025")

# Indirect 2025: Alice → Bob's contacts
seed_sale(user: alice, contact: bob_contacts[1], amount: 11_000, sold_on: "2025-04-03", description: "Alice diagnostics Q2 2025")
seed_sale(user: alice, contact: bob_contacts[2], amount: 7_500,  sold_on: "2025-10-22", description: "Alice genomics Q4 2025")

# ── Budgets ─────────────────────────────────────────────────────────────────
[2024, 2025].each do |year|
  alice_contacts.each do |contact|
    Budget.find_or_create_by!(user: alice, contact: contact, year: year) { |b| b.amount = rand(20_000..60_000) }
  end
  bob_contacts.each do |contact|
    Budget.find_or_create_by!(user: bob, contact: contact, year: year) { |b| b.amount = rand(15_000..50_000) }
  end
  carol_contacts.each do |contact|
    Budget.find_or_create_by!(user: carol, contact: contact, year: year) { |b| b.amount = rand(10_000..40_000) }
  end
end

puts "Seeded: #{User.count} users, #{Contact.count} contacts, #{Sale.count} sales, #{Budget.count} budgets"

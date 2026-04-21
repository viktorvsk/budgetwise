# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.

AccountSetting.first_or_create!(starting_balance: 10_000)

income_categories = [
  { name: "Salary", color: "#22c55e" },
  { name: "Freelance", color: "#86efac" },
  { name: "Investments", color: "#4ade80" },
  { name: "Other Income", color: "#bbf7d0" }
]

expense_categories = [
  { name: "Rent", color: "#ef4444" },
  { name: "Groceries", color: "#f97316" },
  { name: "Utilities", color: "#eab308" },
  { name: "Transport", color: "#3b82f6" },
  { name: "Dining Out", color: "#ec4899" },
  { name: "Healthcare", color: "#8b5cf6" },
  { name: "Entertainment", color: "#06b6d4" },
  { name: "Other Expenses", color: "#94a3b8" }
]

income_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name]) do |c|
    c.category_type = "income"
    c.color = attrs[:color]
  end
end

expense_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name]) do |c|
    c.category_type = "expense"
    c.color = attrs[:color]
  end
end

puts "Seeded #{Category.count} categories and account settings."

if Transaction.count.zero?
  salary = Category.find_by!(name: "Salary")
  rent = Category.find_by!(name: "Rent")
  groceries = Category.find_by!(name: "Groceries")
  utilities = Category.find_by!(name: "Utilities")
  transport = Category.find_by!(name: "Transport")
  dining = Category.find_by!(name: "Dining Out")
  freelance = Category.find_by!(name: "Freelance")

  today = Date.today
  (-5..0).each do |months_ago|
    month = today.beginning_of_month >> months_ago
    Transaction.create!(category: salary, amount: 5000, occurred_on: month + 1, description: "Monthly salary")
    Transaction.create!(category: rent, amount: 1500, occurred_on: month + 1, description: "Rent")
    Transaction.create!(category: groceries, amount: rand(200..350), occurred_on: month + 5)
    Transaction.create!(category: groceries, amount: rand(100..200), occurred_on: month + 15)
    Transaction.create!(category: utilities, amount: rand(80..150), occurred_on: month + 3)
    Transaction.create!(category: transport, amount: rand(50..120), occurred_on: month + 10)
    Transaction.create!(category: dining, amount: rand(100..250), occurred_on: month + 12)
    Transaction.create!(category: freelance, amount: rand(500..1500), occurred_on: month + 20, description: "Freelance project") if [true, false].sample
  end
  puts "Seeded #{Transaction.count} sample transactions."
end

if Projection.count.zero?
  salary = Category.find_by!(name: "Salary")
  rent = Category.find_by!(name: "Rent")
  utilities = Category.find_by!(name: "Utilities")

  next_month = Date.today.beginning_of_month >> 1

  Projection.create!(category: salary, amount: 5000, projected_on: next_month + 1, description: "Monthly salary", is_recurring: true, recurrence_months: 1)
  Projection.create!(category: rent, amount: 1500, projected_on: next_month + 1, description: "Rent", is_recurring: true, recurrence_months: 1)
  Projection.create!(category: utilities, amount: 120, projected_on: next_month + 3, description: "Utilities estimate", is_recurring: true, recurrence_months: 1)
  puts "Seeded #{Projection.count} sample projections."
end

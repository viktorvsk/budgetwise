# frozen_string_literal: true

require "rails_helper"

RSpec.describe("Dashboard", type: :system) do
  before do
    AccountSetting.create!(starting_balance: 1000)
  end

  it "renders the dashboard with balance" do
    visit root_path
    expect(page).to(have_content("Budget Tracker"))
    expect(page).to(have_content("Current Balance"))
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe(ForecastService) do
  let!(:account_setting) { AccountSetting.create!(starting_balance: 10_000) }
  let!(:income_cat) { Category.create!(name: "Salary", category_type: "income", color: "#22c55e") }
  let!(:expense_cat) { Category.create!(name: "Rent", category_type: "expense", color: "#ef4444") }

  subject(:service) { described_class.new }

  describe "#current_balance" do
    context "with no transactions" do
      it "equals the starting balance" do
        expect(service.current_balance).to(eq(10_000))
      end
    end

    context "with income and expense transactions" do
      before do
        Transaction.create!(category: income_cat, amount: 3000, occurred_on: Date.today - 5)
        Transaction.create!(category: expense_cat, amount: 1000, occurred_on: Date.today - 3)
      end

      it "adds income and subtracts expenses" do
        expect(service.current_balance).to(eq(12_000))
      end
    end
  end

  describe "#forecast_with_balance" do
    it "returns 13 months (current + 12 future)" do
      expect(service.forecast_with_balance.size).to(eq(13))
    end

    it "has increasing balance when income exceeds expenses in projections" do
      Projection.create!(
        category: income_cat, amount: 5000, projected_on: Date.today.beginning_of_month >> 1,
        is_recurring: true, recurrence_months: 1
      )
      Projection.create!(
        category: expense_cat, amount: 1000, projected_on: Date.today.beginning_of_month >> 1,
        is_recurring: true, recurrence_months: 1
      )
      forecast = service.forecast_with_balance
      future = forecast.select { |m| m.kind == :future }
      expect(future.first.balance).to(be < future.last.balance)
    end
  end

  describe "#monthly_summary_with_balance" do
    before do
      Transaction.create!(category: income_cat, amount: 2000, occurred_on: Date.today.beginning_of_month - 1)
      Transaction.create!(category: expense_cat, amount: 500, occurred_on: Date.today.beginning_of_month - 1)
    end

    it "reflects past transactions in monthly net" do
      history = service.monthly_summary_with_balance(months_back: 2)
      last_month = history.find { |m| m.month == (Date.today.beginning_of_month << 1) }
      expect(last_month.net).to(eq(1500))
    end
  end

  describe "Projection#occurrences_through" do
    let(:start_date) { Date.today.beginning_of_month >> 1 }

    context "non-recurring projection" do
      let(:proj) { Projection.new(category: income_cat, amount: 500, projected_on: start_date) }

      it "returns exactly one occurrence" do
        expect(proj.occurrences_through(start_date + 90).size).to(eq(1))
      end
    end

    context "recurring monthly projection" do
      let(:proj) do
        Projection.new(
          category: expense_cat, amount: 1000,
          projected_on: start_date,
          is_recurring: true, recurrence_months: 1
        )
      end

      it "returns one occurrence per month through end date" do
        end_date = start_date >> 3
        occurrences = proj.occurrences_through(end_date)
        expect(occurrences.size).to(eq(4))
      end

      it "stops before end date" do
        end_date = start_date >> 1
        occurrences = proj.occurrences_through(end_date)
        expect(occurrences.map { |o| o[:projected_on] }.max).to(be <= end_date)
      end
    end
  end
end

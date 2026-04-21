# frozen_string_literal: true

class ForecastService
  FORECAST_MONTHS = 12
  AVERAGE_LOOKBACK_MONTHS = 3

  MonthData = Data.define(:month, :income, :expenses, :net, :balance, :projected_income, :projected_expenses, :kind)

  def initialize
    @today = Date.today
    @starting_balance = AccountSetting.current.starting_balance
    @transactions = Transaction.includes(:category).all.to_a
    @projections = Projection.includes(:category).all.to_a
  end

  def current_balance
    @starting_balance + @transactions.sum(&:signed_amount)
  end

  def monthly_summary(months_back: 6)
    months_range(-(months_back - 1), 0).map { |month| build_month_data(month) }
  end

  def forecast
    months_range(0, FORECAST_MONTHS).map { |month| build_month_data(month) }
  end

  def average_monthly
    lookback_start = @today.beginning_of_month << AVERAGE_LOOKBACK_MONTHS
    lookback_end = @today.beginning_of_month - 1

    past = @transactions.select { |t| t.occurred_on.between?(lookback_start, lookback_end) }

    income = past.select(&:income?).sum(&:amount)
    expenses = past.select(&:expense?).sum(&:amount)
    months = AVERAGE_LOOKBACK_MONTHS.to_f

    { income: income / months, expenses: expenses / months, net: (income - expenses) / months }
  end

  private

  def months_range(from, to)
    (from..to).map { |offset| (@today.beginning_of_month >> offset) }
  end

  def build_month_data(month)
    month_start = month.beginning_of_month
    month_end = month.end_of_month

    actual_txns = @transactions.select { |t| t.occurred_on.between?(month_start, month_end) }
    proj_entries = projected_entries_for(month_start, month_end)

    actual_income = actual_txns.select(&:income?).sum(&:amount)
    actual_expenses = actual_txns.select(&:expense?).sum(&:amount)
    proj_income = proj_entries.select { |e| e[:category].income? }.sum { |e| e[:amount] }
    proj_expenses = proj_entries.select { |e| e[:category].expense? }.sum { |e| e[:amount] }

    kind = classify_month(month)

    net = if kind == :past
      actual_income - actual_expenses
    elsif kind == :current
      actual_income - actual_expenses + proj_income - proj_expenses
    else
      proj_income - proj_expenses + average_monthly[:net]
    end

    MonthData.new(
      month: month,
      income: actual_income + (kind == :past ? 0 : proj_income + (kind == :future ? average_monthly[:income] : 0)),
      expenses: actual_expenses + (kind == :past ? 0 : proj_expenses + (kind == :future ? average_monthly[:expenses] : 0)),
      net: net,
      balance: nil,
      projected_income: proj_income,
      projected_expenses: proj_expenses,
      kind: kind
    )
  end

  def with_running_balance(months)
    balance = @starting_balance + @transactions
                                   .select { |t| t.occurred_on < months.first.month }
                                   .sum(&:signed_amount)
    months.map do |m|
      balance += m.net
      MonthData.new(**m.to_h.merge(balance: balance))
    end
  end

  def projected_entries_for(month_start, month_end)
    @projections.flat_map { |p| p.occurrences_through(month_end) }
                .select { |e| e[:projected_on].between?(month_start, month_end) }
  end

  def classify_month(month)
    current_month = @today.beginning_of_month
    if month < current_month
      :past
    elsif month == current_month
      :current
    else
      :future
    end
  end

  public

  def monthly_summary_with_balance(months_back: 6)
    with_running_balance(monthly_summary(months_back: months_back))
  end

  def forecast_with_balance
    seed_balance = @starting_balance + @transactions
                                        .select { |t| t.occurred_on < @today.beginning_of_month }
                                        .sum(&:signed_amount)
    months = forecast
    balance = seed_balance
    months.map do |m|
      balance += m.net
      MonthData.new(**m.to_h.merge(balance: balance))
    end
  end
end

# frozen_string_literal: true

class DashboardController < ApplicationController
  def index
    @forecast = ForecastService.new
    @history = @forecast.monthly_summary_with_balance(months_back: 6)
    @projection = @forecast.forecast_with_balance
    @current_balance = @forecast.current_balance
    @avg = @forecast.average_monthly
    @account_setting = AccountSetting.current
  end
end

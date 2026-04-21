# frozen_string_literal: true

module ApplicationHelper
  def money(amount, show_sign: false)
    return "—" if amount.nil?
    sign = show_sign && amount > 0 ? "+" : ""
    "#{sign}#{number_to_currency(amount, unit: '$', precision: 2)}"
  end

  def pct_bar_width(value, max)
    return 0 if max.zero?
    [(value.abs / max.abs * 100).round, 100].min
  end

  def month_label(date)
    date.strftime("%b %Y")
  end

  def balance_color(amount)
    return "text-base-content" if amount.nil?
    amount >= 0 ? "text-success" : "text-error"
  end

  def net_badge_class(net)
    net >= 0 ? "badge-success" : "badge-error"
  end
end

# frozen_string_literal: true

class Projection < ApplicationRecord
  belongs_to :category

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :projected_on, presence: true
  validates :recurrence_months, numericality: { greater_than: 0, only_integer: true }, allow_nil: true

  scope :by_date, -> { order(projected_on: :asc) }

  delegate :income?, :expense?, :category_type, to: :category

  def signed_amount
    income? ? amount : -amount
  end

  def occurrences_through(end_date)
    return [projection_occurrence(projected_on)] if !is_recurring || recurrence_months.blank?
    return [] if projected_on > end_date

    [].tap do |list|
      current = projected_on
      while current <= end_date
        list << projection_occurrence(current)
        current = current >> recurrence_months
      end
    end
  end

  private

  def projection_occurrence(date)
    { amount: amount, projected_on: date, category: category, signed_amount: signed_amount, description: description }
  end
end

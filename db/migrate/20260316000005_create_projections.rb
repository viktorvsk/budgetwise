# frozen_string_literal: true

class CreateProjections < ActiveRecord::Migration[8.2]
  def change
    create_table :projections do |t|
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :description
      t.date :projected_on, null: false
      t.references :category, null: false, foreign_key: true
      t.boolean :is_recurring, null: false, default: false
      t.integer :recurrence_months
      t.timestamps
    end

    add_index :projections, :projected_on
  end
end

# frozen_string_literal: true

class CreateTransactions < ActiveRecord::Migration[8.2]
  def change
    create_table :transactions do |t|
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :description
      t.date :occurred_on, null: false
      t.references :category, null: false, foreign_key: true
      t.timestamps
    end

    add_index :transactions, :occurred_on
  end
end

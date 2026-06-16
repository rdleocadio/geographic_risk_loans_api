class CreateLoans < ActiveRecord::Migration[8.1]
  def change
    create_table :loans do |t|
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :state, null: false

      t.timestamps
    end

    add_index :loans, :state
  end
end

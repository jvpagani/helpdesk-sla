class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :status, null: false, default: "open"
      t.string :priority, null: false
      t.datetime :sla_due_at, null: false
      t.datetime :resolved_at
      t.references :customer, null: false, foreign_key: { to_table: :users }
      t.references :agent, foreign_key: { to_table: :users }

      t.timestamps
    end
    add_index :tickets, :sla_due_at
  end
end

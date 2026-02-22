class CreateSales < ActiveRecord::Migration[7.2]
  def change
    create_table :sales do |t|
      t.references :contact,     null: false, foreign_key: true, index: true
      t.references :user,        null: false, foreign_key: true, index: true
      t.decimal    :amount,      null: false, precision: 12, scale: 2
      t.date       :sold_on,     null: false
      t.string     :description

      t.timestamps
    end

    add_index :sales, [:user_id, :sold_on]
    add_index :sales, [:contact_id, :sold_on]
  end
end

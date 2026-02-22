class CreateContacts < ActiveRecord::Migration[7.2]
  def change
    create_table :contacts do |t|
      t.string  :name,    null: false
      t.string  :email
      t.string  :phone
      t.string  :company
      t.text    :notes
      t.references :primary_user, null: false, foreign_key: { to_table: :users }, index: true

      t.timestamps
    end
  end
end

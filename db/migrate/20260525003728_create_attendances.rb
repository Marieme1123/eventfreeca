class CreateAttendances < ActiveRecord::Migration[8.1]
  def change
    create_table :attendances do |t|
      t.references :user, null: false, foreign_key: false
      t.references :event, null: false, foreign_key: false
      t.string :stripe_charge_id

      t.timestamps
    end
  end
end

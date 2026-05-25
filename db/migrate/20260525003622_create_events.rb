class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title
      t.text :description
      t.integer :price
      t.string :location
      t.datetime :starts_at
      t.references :user, null: false, foreign_key: false

      t.timestamps
    end
  end
end

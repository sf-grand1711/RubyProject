class CreateAds < ActiveRecord::Migration[8.0]
  def change
    create_table :ads do |t|
      t.string :title
      t.text :description
      t.decimal :price
      t.string :category
      t.string :contact_email
      t.string :contact_phone
      t.string :image_url
      t.integer :views
      t.integer :user_id

      t.timestamps
    end
  end
end

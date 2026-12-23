class AddFeaturedToTaggings < ActiveRecord::Migration[8.0]
  def change
    add_column :taggings, :featured, :boolean, default: false, null: false
    add_index :taggings, :featured
  end
end

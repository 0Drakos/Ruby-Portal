class CreateConversations < ActiveRecord::Migration[8.1]
  def change
    create_table :conversations do |t|
      t.string :name
      t.boolean :group

      t.timestamps
    end
  end
end

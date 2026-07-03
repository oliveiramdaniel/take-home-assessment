# frozen_string_literal: true

class CreateAccountMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :account_memberships, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.string :role, limit: 16, null: false

      t.timestamps
    end

    add_index :account_memberships, [ :account_id, :user_id ], unique: true
  end
end

# frozen_string_literal: true

class CreateAccountInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :account_invitations, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :invited_by, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :email, null: false
      t.string :token, null: false
      t.datetime :accepted_at

      t.timestamps
    end

    add_index :account_invitations, :token, unique: true
    add_index :account_invitations, [ :account_id, :email ], unique: true
  end
end

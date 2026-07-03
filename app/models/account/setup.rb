# frozen_string_literal: true

# Creates a user's personal account and makes them its owner. The entry point
# for turning a freshly registered user into a tenant.
class Account::Setup
  def self.call(user:)
    account = Account.create!(
      name: "#{user.username}'s account",
      personal: true
    )

    account.add_member(user, role: :owner)

    account
  end
end

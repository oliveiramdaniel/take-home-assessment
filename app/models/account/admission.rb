# frozen_string_literal: true

# Admits an existing user into an account, optionally accepting the invitation
# that brought them in. Configured with the target account, then called per user.
class Account::Admission
  attr_reader :account

  def initialize(account:)
    @account = account
  end

  def call(user:, role: :member, invitation: nil)
    account.transaction do
      membership = account.add_member(user, role:)
      invitation&.accept
      membership
    end
  end
end

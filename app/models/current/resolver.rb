# frozen_string_literal: true

# Turns a signed-in user plus an optional requested account id into the account
# the request should act within. Resolution fails soft: an unknown or
# unauthorized id falls back to the user's default account rather than raising.
module Current::Resolver
  extend self

  def account_for(user:, account_id: nil)
    return unless user

    requested(user:, account_id:) || default(user:)
  end

  private

  def requested(user:, account_id:)
    return unless account_id

    user.accounts.find_by(id: account_id)
  end

  def default(user:)
    user.accounts.find_by(personal: true) || user.accounts.first
  end
end

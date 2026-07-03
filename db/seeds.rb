# frozen_string_literal: true

# Development seed data. Idempotent: safe to run repeatedly.
#
# Records go through the same aggregates and command objects the app uses
# (Account::Setup, account.add_member, ...) rather than raw inserts, so the
# seeds exercise real domain rules. Every user shares the password below.

PASSWORD = "password"

def seed_user(email:, username:)
  User.find_or_create_by!(email: email) do |user|
    user.username = username
    user.password = PASSWORD
  end
end

# People ----------------------------------------------------------------------
alice = seed_user(email: "alice@example.com", username: "alice")
bob   = seed_user(email: "bob@example.com",   username: "bob")
carol = seed_user(email: "carol@example.com", username: "carol")
dave  = seed_user(email: "dave@example.com",  username: "dave")

# Personal accounts (one per user) --------------------------------------------
[ alice, bob, carol, dave ].each do |user|
  Account::Setup.call(user: user) unless user.accounts.exists?(personal: true)
end

# A shared team account, with a spread of roles -------------------------------
team = Account.find_or_create_by!(name: "Acme", personal: false)
team.add_member(alice, role: :owner)
team.add_member(bob,   role: :admin)
team.add_member(carol, role: :member)

# Pending invitations to the team (dave is not a member yet) ------------------
[ "dave@example.com", "newcomer@example.com" ].each do |email|
  Account::Invitation.find_or_create_by!(account: team, email: email) do |invitation|
    invitation.invited_by = alice
  end
end

puts "Seeded #{User.count} users, #{Account.count} accounts, " \
     "#{Account::Membership.count} memberships, #{Account::Invitation.count} invitations."

# frozen_string_literal: true

class Account < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :invitations, dependent: :destroy

  has_one :ownership, -> { owner }, class_name: "Membership", inverse_of: :account, dependent: nil
  has_one :owner, through: :ownership, source: :user

  validates :name, presence: true

  normalizes :name, with: -> { it.strip }

  def member?(user)           = memberships.granted_to?(user)
  def add_member(user, role:) = memberships.grant(user, role:)
  def owner_or_admin?(user)   = memberships.owner_or_admin?(user)

  def invite(email:, invited_by:) = invitations.new(email:, invited_by:)
end

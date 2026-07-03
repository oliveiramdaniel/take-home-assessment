# frozen_string_literal: true

class Account::Invitation < ApplicationRecord
  belongs_to :account
  belongs_to :invited_by, class_name: "User"

  has_secure_token :token

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :account_id, message: "has already been invited to this account" }

  normalizes :email, with: -> { it.strip.downcase }

  after_create :deliver_later

  scope :pending,  -> { where(accepted_at: nil) }
  scope :accepted, -> { where.not(accepted_at: nil) }

  def accepted? = accepted_at.present?
  def pending?  = accepted_at.nil?

  def addressed_to?(user) = user&.email == email

  def acceptable_by?(user)
    pending? && addressed_to?(user) && !account.member?(user)
  end

  def accept
    return false if accepted?

    update_column(:accepted_at, Time.current)
  end

  def deliver_now   = Account::InvitationMailer.invite(self).deliver_now
  def deliver_later = Account::InvitationMailer.invite(self).deliver_later
end

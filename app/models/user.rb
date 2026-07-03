# frozen_string_literal: true

class User < ApplicationRecord
  USERNAME_FORMAT = /\A[a-zA-Z0-9_]+\z/

  has_secure_password

  has_many :memberships, class_name: "Account::Membership", dependent: :destroy
  has_many :accounts, through: :memberships

  with_options presence: true do
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: true

    validates :username, uniqueness: true,
                         length: { in: 3..30 },
                         format: { with: USERNAME_FORMAT, message: "only allows letters, numbers, and underscores" }

    validates :password, confirmation: true, length: { minimum: 8 }, if: -> { new_record? || password.present? }
  end

  validates :pending_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validate  :pending_email_available, if: -> { pending_email.present? }

  normalizes :email, with: -> { it.strip.downcase }
  normalizes :username, with: -> { it.strip.downcase }
  normalizes :pending_email, with: -> { it.strip.downcase.presence }

  generates_token_for(:reset_password, expires_in: 15.minutes) { password_salt&.last(10) }
  generates_token_for(:email_confirmation, expires_in: 24.hours) { email }
  generates_token_for(:email_change, expires_in: 24.hours) { pending_email }

  def initials = username.to_s[0, 2].upcase

  def email_change_pending?           = pending_email.present?
  def request_email_change(new_email) = update(pending_email: new_email)

  # Promotes the pending address to the live email once the new address is
  # confirmed. Returns false (re-running validations) if the address was taken
  # between the request and the confirmation.
  def confirm_email_change!
    return false if pending_email.blank?

    update(email: pending_email, pending_email: nil)
  end

  def deliver_password_reset_now              = User::PasswordsMailer.reset(self).deliver_now
  def deliver_password_reset_later            = User::PasswordsMailer.reset(self).deliver_later
  def deliver_email_change_confirmation_now   = User::EmailsMailer.confirm(self).deliver_now
  def deliver_email_change_confirmation_later = User::EmailsMailer.confirm(self).deliver_later

  private

  def pending_email_available
    if pending_email == email
      errors.add(:pending_email, "is already your email address")
    elsif User.where.not(id: id).exists?(email: pending_email)
      errors.add(:pending_email, "has already been taken")
    end
  end
end

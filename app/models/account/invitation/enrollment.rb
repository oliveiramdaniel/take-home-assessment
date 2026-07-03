# frozen_string_literal: true

# Registers a brand-new user from a pending invitation and admits them into the
# inviting account in a single transaction. Returns the user — persisted on
# success, or carrying validation errors so the controller can re-render the
# acceptance form.
#
# The user's email always comes from the invitation, never from the form, so a
# visitor cannot enroll under an address they were not invited with.
module Account::Invitation::Enrollment
  def self.call(invitation:, username:, password:, password_confirmation:)
    user = User.new(email: invitation.email, username:, password:, password_confirmation:)

    return user unless user.valid?

    user.transaction do
      user.save!
      Account::Admission.new(account: invitation.account).call(user:, invitation:)
    end

    user
  rescue ActiveRecord::RecordInvalid
    user
  end
end

# frozen_string_literal: true

require "test_helper"

class User::EmailsMailerTest < ActionMailer::TestCase
  test "confirm is addressed to the pending address and carries the confirmation link" do
    user = users(:alice)
    user.update!(pending_email: "new@example.com")

    mail = User::EmailsMailer.confirm(user)

    assert_equal [ "new@example.com" ], mail.to
    assert_equal "Confirm your new email address", mail.subject
    assert_match "/user/email_change/edit", mail.body.encoded
  end
end

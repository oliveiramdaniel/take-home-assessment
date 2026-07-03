# frozen_string_literal: true

require "test_helper"

class Current::ResolverTest < ActiveSupport::TestCase
  test "returns nil without a user" do
    assert_nil Current::Resolver.account_for(user: nil, account_id: accounts(:acme).id)
  end

  test "honors a requested account the user belongs to" do
    account = Current::Resolver.account_for(user: users(:alice), account_id: accounts(:acme).id)

    assert_equal accounts(:acme), account
  end

  test "ignores a requested account the user does not belong to" do
    account = Current::Resolver.account_for(user: users(:bob), account_id: accounts(:alice_personal).id)

    assert_equal accounts(:acme), account
  end

  test "falls back to the personal account when none is requested" do
    account = Current::Resolver.account_for(user: users(:alice))

    assert_equal accounts(:alice_personal), account
  end

  test "falls back to the first account when there is no personal one" do
    account = Current::Resolver.account_for(user: users(:bob))

    assert_equal accounts(:acme), account
  end
end

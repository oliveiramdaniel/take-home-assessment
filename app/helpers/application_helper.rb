module ApplicationHelper
  # Which tab of the account shell (settings layout) is active. Account-tab
  # pages live under web/user/settings; Team-tab pages under web/account.
  def settings_section
    controller_path.start_with?("web/account") ? :team : :account
  end
end

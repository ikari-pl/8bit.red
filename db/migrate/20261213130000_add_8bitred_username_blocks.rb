# frozen_string_literal: true

# 4.3 kept extra reserved usernames in config/settings.yml. Upstream moved
# reservations to the username_blocks table (4.5) and only seeds its own list,
# so carry 8bit.red's additions over.
class Add8bitredUsernameBlocks < ActiveRecord::Migration[8.0]
  USERNAMES = %w(retrofun retrofunpl ikari).freeze

  def up
    # Same call as upstream's db/seeds/05_blocked_usernames.rb, so the model
    # computes normalized_username (homoglyph folding) itself.
    USERNAMES.each do |name|
      ::UsernameBlock.create_with(username: name, exact: true).find_or_create_by(username: name)
    end
  end

  def down
    ::UsernameBlock.where(username: USERNAMES).delete_all
  end
end

# frozen_string_literal: true

# 4.3 shipped the 8bit.red schemes as nine themes (red, red-wine, red-smoke,
# each dark, -light and -auto). Since 4.6 a theme has colour variants and the
# colour scheme is a separate user setting, so they become theme '8bitred'
# with web.theme_color red/wine/smoke and web.color_scheme dark/light/auto.
# Upstream's MigrateUserTheme skips themes it does not know, so do it here.
class Migrate8bitredThemes < ActiveRecord::Migration[8.0]
  disable_ddl_transaction!

  # Dummy classes, to make migration possible across version changes
  class User < ApplicationRecord; end
  class Setting < ApplicationRecord; end

  OLD_THEME = /\Ared(?:-(?<color>wine|smoke))?(?:-(?<scheme>light|auto))?\z/

  def up
    User.where.not(settings: nil).find_each do |user|
      settings = JSON.parse(user.attributes_before_type_cast['settings'])
      next unless settings.is_a?(Hash) && (match = OLD_THEME.match(settings['theme'].to_s))

      settings['theme'] = '8bitred'
      settings['web.theme_color'] = match[:color] || 'red'
      settings['web.color_scheme'] = match[:scheme] || 'dark'
      user.update_column('settings', JSON.generate(settings))
    end

    migrate_site_default
  end

  def down; end

  private

  def migrate_site_default
    Setting.reset_column_information
    setting = Setting.find_by(var: 'theme')
    return if setting.nil? || setting.attributes['value'].blank?

    theme = YAML.safe_load(setting.attributes['value'], permitted_classes: [ActiveSupport::HashWithIndifferentAccess, Symbol])
    match = OLD_THEME.match(theme.to_s)
    return if match.nil?

    setting.update_column('value', "--- 8bitred\n")
    color = Setting.find_or_initialize_by(var: 'theme_color')
    color.value = "--- #{match[:color] || 'red'}\n"
    color.save!(validate: false)
  end
end

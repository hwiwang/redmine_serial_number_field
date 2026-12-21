Redmine::Plugin.register :redmine_serial_number_field do
  name 'Redmine Serial Number Field'
  author 'Matsukei Co.,Ltd'
  description 'Add a format to be serial number in the specified format as a issue custom field.'
  version '4.0.0'
  requires_redmine version_or_higher: '5.0'
  url 'https://github.com/hwiwang/redmine_serial_number_field'
  author_url 'http://www.matsukei.co.jp/'
end

require_relative 'lib/serial_number_field'

# Run setup immediately: plugin initializers are already executing inside a
# to_prepare callback, so a newly registered to_prepare block would not run
# during the initial production boot. Keep the to_prepare hook for reloads.
SerialNumberField.setup!

Rails.application.config.to_prepare do
  SerialNumberField.setup!
end

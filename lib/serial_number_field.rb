require 'pathname'

module SerialNumberField
  def self.root
    @root ||= Pathname.new(File.expand_path('..', __dir__))
  end

  def self.setup!
    # Trigger Zeitwerk autoload & registration
    SerialNumberField::Format
    SerialNumberField::Hooks::IssueViewHook

    unless Issue.included_modules.include?(SerialNumberField::Patches::IssuePatch)
      Issue.include(SerialNumberField::Patches::IssuePatch)
    end

    unless IssueCustomField.ancestors.include?(SerialNumberField::Patches::IssueCustomFieldPatch)
      IssueCustomField.prepend(SerialNumberField::Patches::IssueCustomFieldPatch)
    end
  end
end

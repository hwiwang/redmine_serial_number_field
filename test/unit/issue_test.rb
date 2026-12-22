require File.expand_path('../../test_helper', __FILE__)

class SerialNumberField::IssueTest < ActiveSupport::TestCase
  include Redmine::I18n

  def setup
    set_language_if_valid 'en'
    @default_custom_field = create_default_serial_number_field
  end

  def teardown
    User.current = nil
  end

  def test_create_with_changed_serial_number_halfway
    issue = Issue.new(:project_id => 1, :tracker_id => 1, :author_id => 3, :subject => 'test_create_1')
    assert issue.save
    assert_added_serial_number(issue.id, 'MCC-0001', @default_custom_field)

    # changed regexp(forced)
    @default_custom_field.update(regexp: 'ABC-{0001}')

    issue = Issue.new(:project_id => 1, :tracker_id => 3, :author_id => 3, :subject => 'test_create_2')
    assert issue.save
    assert_added_serial_number(issue.id, 'MCC-0002', @default_custom_field)
  end

  def test_project_and_tracker_display_name_and_rename_sync
    cf = IssueCustomField.create!(
      field_format: 'serial_number',
      name: 'pt_sn',
      regexp: '{project_name}-{tracker_name}-{0000}',
      is_required: '0',
      is_filter: '1',
      searchable: '1',
      visible: '1',
      is_for_all: '1',
      role_ids: []
    )
    Tracker.all.each { |tracker| tracker.custom_fields << cf }

    project = Project.find(1)
    tracker = Tracker.find(1)
    other_tracker = Tracker.find(3)

    issue1 = Issue.create!(project_id: project.id, tracker_id: tracker.id, author_id: 3, subject: 'pt_1')
    issue2 = Issue.create!(project_id: project.id, tracker_id: tracker.id, author_id: 3, subject: 'pt_2')
    issue3 = Issue.create!(project_id: project.id, tracker_id: other_tracker.id, author_id: 3, subject: 'pt_3')

    assert_added_serial_number(issue1.id, "#{project.name}-#{tracker.name}-0001", cf)
    assert_added_serial_number(issue2.id, "#{project.name}-#{tracker.name}-0002", cf)
    assert_added_serial_number(issue3.id, "#{project.name}-#{other_tracker.name}-0001", cf)

    # Rename project: existing numbers update to the new name and sequence continues.
    project.update!(name: 'Renamed Project-A')
    assert_added_serial_number(issue1.id, "Renamed Project-A-#{tracker.name}-0001", cf)
    assert_added_serial_number(issue2.id, "Renamed Project-A-#{tracker.name}-0002", cf)
    assert_added_serial_number(issue3.id, "Renamed Project-A-#{other_tracker.name}-0001", cf)

    issue4 = Issue.create!(project_id: project.id, tracker_id: tracker.id, author_id: 3, subject: 'pt_4')
    assert_added_serial_number(issue4.id, "Renamed Project-A-#{tracker.name}-0003", cf)

    # Rename tracker: existing numbers update to the new name and sequence continues.
    tracker.update!(name: 'FWD-Punch')
    assert_added_serial_number(issue1.id, 'Renamed Project-A-FWD-Punch-0001', cf)
    assert_added_serial_number(issue2.id, 'Renamed Project-A-FWD-Punch-0002', cf)
    assert_added_serial_number(issue4.id, 'Renamed Project-A-FWD-Punch-0003', cf)
    assert_added_serial_number(issue3.id, "Renamed Project-A-#{other_tracker.name}-0001", cf)

    issue5 = Issue.create!(project_id: project.id, tracker_id: tracker.id, author_id: 3, subject: 'pt_5')
    assert_added_serial_number(issue5.id, 'Renamed Project-A-FWD-Punch-0004', cf)
  end

  def test_sequence_overflow_preserves_prefix
    issue1 = Issue.create!(project_id: 1, tracker_id: 1, author_id: 3, subject: 'overflow_1')
    cv = CustomValue.find_by!(custom_field_id: @default_custom_field.id, customized_type: 'Issue', customized_id: issue1.id)
    cv.update!(value: 'MCC-9999')

    issue2 = Issue.create!(project_id: 1, tracker_id: 1, author_id: 3, subject: 'overflow_2')
    assert_added_serial_number(issue2.id, 'MCC-10000', @default_custom_field)
  end

end

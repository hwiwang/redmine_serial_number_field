module SerialNumberField
  class Format < Redmine::FieldFormat::Base
    NAME = 'serial_number'

    add NAME
    self.searchable_supported = true
    self.customized_class_names = %w(Issue)
    self.form_partial = 'custom_fields/formats/serial_number'

    FORMAT_WRAPPER = /\{(.+?)\}/
    LIKE_ESCAPE_CHAR = '!'
    DATE_FORMATS = {
      yyyy: { strftime: '%Y',     financial_year: false },
      yy:   { strftime: '%y',     financial_year: false },
      YYYY: { strftime: '%Y',     financial_year: true },
      YY:   { strftime: '%y',     financial_year: true },
      ISO:  { strftime: '%Y%m%d', financial_year: false }
    }.freeze

    def validate_custom_field(custom_field)
      value = custom_field.regexp.to_s
      errors = []

      errors << [:regexp, :end_must_numeric_format_in_serial_number] unless value =~ /\{0+\}\z/
      replace_format_value(custom_field) do |format_value|
        unless format_value =~ /\A0+\z/
          errors << [:regexp, :invalid_format_in_serial_number] unless date_format_keys.include?(format_value)
        end
      end

      errors.uniq
    end

    def generate_value(custom_field, issue)
      datetime = (issue.created_on || Time.current).to_datetime
      value = max_custom_value(custom_field, datetime)

      if value.present?
        value.next
      else
        generate_first_value(custom_field, datetime)
      end
    end

    private

      def date_format_keys
        @date_format_keys ||= DATE_FORMATS.keys.map(&:to_s)
      end

      def max_custom_value(custom_field, datetime)
        matcher, like_pattern = build_pattern_parts(custom_field, datetime)

        custom_field.custom_values
                    .where("value LIKE ? ESCAPE '#{LIKE_ESCAPE_CHAR}'", like_pattern)
                    .order(value: :desc)
                    .pluck(:value)
                    .find { |val| matcher.match?(val) }
      end

      def replace_format_value(custom_field)
        return unless block_given?

        custom_field.regexp.to_s.gsub(FORMAT_WRAPPER) do |_format_value_with_brace|
          yield(Regexp.last_match(1).dup)
        end
      end

      # Builds both an anchored Ruby Regexp (with escaped literals) and a SQL LIKE pattern.
      # e.g. 'A.B-{yyyy}-{000}' -> [/\AA\.B-2026-\d{3}\z/, 'A.B-2026-___']
      def build_pattern_parts(custom_field, datetime)
        pattern = custom_field.regexp.to_s
        regex_parts = []
        like_parts = []
        last_pos = 0

        pattern.scan(FORMAT_WRAPPER) do |match|
          match_data = Regexp.last_match
          literal = pattern[last_pos...match_data.begin(0)]
          if literal.present?
            regex_parts << Regexp.escape(literal)
            like_parts << ActiveRecord::Base.sanitize_sql_like(literal, LIKE_ESCAPE_CHAR)
          end

          format_value = match[0]
          if date_format_keys.include?(format_value)
            date_val = generate_date_value(format_value, datetime)
            regex_parts << Regexp.escape(date_val)
            like_parts << ActiveRecord::Base.sanitize_sql_like(date_val, LIKE_ESCAPE_CHAR)
          else
            regex_parts << generate_number_matcher(format_value)
            like_parts << ('_' * format_value.size)
          end

          last_pos = match_data.end(0)
        end

        trailing = pattern[last_pos..]
        if trailing.present?
          regex_parts << Regexp.escape(trailing)
          like_parts << ActiveRecord::Base.sanitize_sql_like(trailing, LIKE_ESCAPE_CHAR)
        end

        [Regexp.new("\\A#{regex_parts.join}\\z"), like_parts.join]
      end

      # e.g. '\d{3}'
      def generate_number_matcher(format_value)
        "\\d{#{format_value.size}}"
      end

      def generate_first_value(custom_field, datetime)
        replace_format_value(custom_field) do |format_value|
          if date_format_keys.include?(format_value)
            generate_date_value(format_value, datetime)
          else
            generate_number_value(format_value)
          end
        end
      end

      # e.g. '2015' (financial_year uses Japanese fiscal year starting April 1)
      def generate_date_value(format_value, datetime)
        parse_conf = DATE_FORMATS[format_value.to_sym]
        target_date =
          if parse_conf[:financial_year]
            fy_year = datetime.month < 4 ? datetime.year - 1 : datetime.year
            Date.new(fy_year, 4, 1)
          else
            datetime
          end

        target_date.strftime(parse_conf[:strftime])
      end

      # e.g. '0001'
      def generate_number_value(format_value)
        '1'.rjust(format_value.size, '0')
      end
  end
end

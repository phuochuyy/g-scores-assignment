require "csv"

# Imports exam scores from a CSV file in batches using a single upsert per batch.
#
# The official 2024 dataset uses Vietnamese headers (sbd, toan, ngu_van, ...);
# English headers matching the column names are accepted as well. Re-running an
# import is idempotent: existing rows are updated by registration number.
class CsvImporterService
  BATCH_SIZE = 5_000

  HEADER_ALIASES = {
    "sbd" => "registration_number",
    "toan" => "math",
    "ngu_van" => "literature",
    "ngoai_ngu" => "foreign_language",
    "vat_li" => "physics",
    "hoa_hoc" => "chemistry",
    "sinh_hoc" => "biology",
    "lich_su" => "history",
    "dia_li" => "geography",
    "gdcd" => "civic_education",
    "ma_ngoai_ngu" => "foreign_language_code"
  }.freeze

  Result = Data.define(:imported, :errors)

  def initialize(file_path, batch_size: BATCH_SIZE, logger: Rails.logger)
    @file_path = file_path
    @batch_size = batch_size
    @logger = logger
  end

  def import
    imported = 0
    errors = 0

    rows.each_slice(@batch_size) do |batch|
      records = {}
      batch.each do |row, line|
        if (record = build_record(row))
          # Keep the last occurrence: one upsert cannot touch the same row twice.
          records[record[:registration_number]] = record
        else
          errors += 1
          log_invalid(row, line)
        end
      end
      next if records.empty?

      # upsert_all fills created_at/updated_at automatically.
      Student.upsert_all(records.values, unique_by: :registration_number, update_only: updatable_columns)
      imported += records.size
      @logger.info("[CsvImporter] Imported #{imported} records...")
    end

    StatisticsService.clear_cache
    @logger.info("[CsvImporter] Done. Imported: #{imported}, errors: #{errors}")
    Result.new(imported:, errors:)
  end

  private

  def rows
    Enumerator.new do |yielder|
      line = 1
      CSV.foreach(@file_path, headers: true, header_converters: ->(h) { normalize_header(h) }) do |row|
        line += 1
        yielder << [ row, line ]
      end
    end
  end

  def normalize_header(header)
    key = header.to_s.strip.downcase
    HEADER_ALIASES.fetch(key, key)
  end

  def build_record(row)
    registration_number = row["registration_number"].to_s.strip
    return unless Student.valid_registration_number?(registration_number)

    scores = Student::SUBJECTS.to_h { |subject| [ subject.to_sym, parse_score(row[subject]) ] }
    return if scores.value?(:invalid)

    {
      registration_number: registration_number,
      **scores,
      foreign_language_code: row["foreign_language_code"].presence&.strip
    }
  end

  def parse_score(value)
    return if value.blank?

    score = BigDecimal(value.to_s.strip)
    score.between?(0, 10) ? score : :invalid
  rescue ArgumentError
    :invalid
  end

  def updatable_columns
    @updatable_columns ||= [ *Student::SUBJECTS.map(&:to_sym), :foreign_language_code ]
  end

  def log_invalid(row, line)
    @logger.warn("[CsvImporter] Skipping invalid row at line #{line}: #{row.to_h.inspect}")
  end
end

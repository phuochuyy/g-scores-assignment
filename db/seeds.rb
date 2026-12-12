# Seeds the students table from a CSV file when it is empty.
# The full dataset is not committed; download it to db/data/ (see README) or set CSV_PATH.
if Student.exists?
  puts "Students already present (#{Student.count}). Skipping seed."
else
  path = ENV["CSV_PATH"].presence || Rails.root.join("db/data/diem_thi_thpt_2024.csv").to_s

  if File.exist?(path)
    result = CsvImporterService.new(path, logger: ActiveSupport::Logger.new($stdout)).import
    puts "Seed completed: #{result.imported} records imported, #{result.errors} invalid rows skipped."
  else
    puts "CSV file not found at #{path}. See README for how to obtain the dataset."
  end
end

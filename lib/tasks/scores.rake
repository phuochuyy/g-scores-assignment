namespace :scores do
  desc "Import exam scores from CSV. Usage: bin/rails \"scores:import[path/to/file.csv]\" (defaults to CSV_PATH or db/data/diem_thi_thpt_2024.csv)"
  task :import, [ :path ] => :environment do |_task, args|
    path = args[:path].presence || ENV["CSV_PATH"].presence || Rails.root.join("db/data/diem_thi_thpt_2024.csv").to_s
    abort "CSV file not found: #{path}" unless File.exist?(path)

    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = CsvImporterService.new(path, logger: ActiveSupport::Logger.new($stdout)).import
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

    puts format("Imported %d records (%d invalid rows skipped) in %.1fs", result.imported, result.errors, elapsed)
  end
end

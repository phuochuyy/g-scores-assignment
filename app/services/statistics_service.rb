# Aggregates score statistics directly in PostgreSQL so the whole table never
# has to be loaded into Ruby. Results are cached because the dataset is static
# between imports; call StatisticsService.clear_cache after importing data.
class StatisticsService
  CACHE_KEY = "statistics_service/v1"
  CACHE_TTL = 12.hours

  def self.clear_cache
    Rails.cache.delete("#{CACHE_KEY}/subjects")
  end

  # Returns { "math" => [{ level: "excellent", count: 12, percentage: 3.5 }, ...], ... }
  def all_subjects_statistics
    Rails.cache.fetch("#{CACHE_KEY}/subjects", expires_in: CACHE_TTL) do
      build_subject_statistics(Student.pick(*aggregate_selects))
    end
  end

  def subject_statistics(subject)
    all_subjects_statistics.fetch(subject.to_s)
  end

  def top_group_a_students(limit = 10)
    Student.top_group_a(limit).to_a
  end

  private

  # One SELECT with a COUNT(*) FILTER (...) per subject/level pair, plus a
  # COUNT(subject) per subject for the number of candidates who took it.
  def aggregate_selects
    table = Student.arel_table

    Student::SUBJECTS.flat_map do |subject|
      column = table[subject]
      level_counts = level_ranges.map do |_key, min, max|
        condition = column.gteq(min)
        condition = condition.and(column.lt(max)) if max
        Arel.star.count.filter(condition)
      end
      level_counts + [ column.count ]
    end
  end

  def build_subject_statistics(row)
    values = Array(row).map(&:to_i).each_slice(level_ranges.size + 1).to_a

    Student::SUBJECTS.zip(values).to_h do |subject, counts|
      *level_counts, total = counts
      stats = level_ranges.zip(level_counts).map do |(key, _min, _max), count|
        { level: key, count: count, percentage: percentage(count, total) }
      end
      [ subject, stats ]
    end
  end

  # [[key, min, exclusive_max_or_nil], ...] derived from Student::SCORE_LEVELS.
  def level_ranges
    @level_ranges ||= Student::SCORE_LEVELS.each_with_index.map do |level, index|
      upper = index.zero? ? nil : Student::SCORE_LEVELS[index - 1][:min]
      [ level[:key], level[:min], upper ]
    end
  end

  def percentage(count, total)
    return 0.0 if total.zero?

    (count.to_f / total * 100).round(2)
  end
end

class Student < ApplicationRecord
  REGISTRATION_NUMBER_FORMAT = /\A[0-9]{8}\z/

  SUBJECTS = %w[
    math literature foreign_language physics chemistry
    biology history geography civic_education
  ].freeze

  GROUP_A_SUBJECTS = %w[math physics chemistry].freeze

  # Score levels, highest first. A score belongs to the first level whose
  # minimum it reaches. Shared by Ruby (#score_level) and SQL (StatisticsService).
  SCORE_LEVELS = [
    { key: "excellent", min: 8 },
    { key: "good",      min: 6 },
    { key: "average",   min: 4 },
    { key: "poor",      min: 0 }
  ].freeze

  validates :registration_number, presence: true, uniqueness: true,
                                  format: { with: REGISTRATION_NUMBER_FORMAT }
  validates(*SUBJECTS, numericality: { in: 0..10 }, allow_nil: true)

  scope :with_group_a_scores, -> { where.not(math: nil).where.not(physics: nil).where.not(chemistry: nil) }
  scope :top_group_a, ->(limit = 10) {
    with_group_a_scores
      .order(Arel.sql("(math + physics + chemistry) DESC"), :registration_number)
      .limit(limit)
  }

  def self.valid_registration_number?(value)
    value.to_s.match?(REGISTRATION_NUMBER_FORMAT)
  end

  def score_for(subject)
    raise ArgumentError, "Unknown subject: #{subject}" unless SUBJECTS.include?(subject.to_s)

    public_send(subject)
  end

  def group_a_scores?
    GROUP_A_SUBJECTS.all? { |subject| score_for(subject).present? }
  end

  # Average of Math, Physics and Chemistry, or nil when any of them is missing.
  def group_a_average
    return unless group_a_scores?

    (GROUP_A_SUBJECTS.sum { |subject| score_for(subject) } / GROUP_A_SUBJECTS.size).round(2)
  end

  def score_level(subject)
    score = score_for(subject)
    return if score.nil?

    SCORE_LEVELS.find { |level| score >= level[:min] }[:key]
  end

  def subjects_taken_count
    SUBJECTS.count { |subject| score_for(subject).present? }
  end
end

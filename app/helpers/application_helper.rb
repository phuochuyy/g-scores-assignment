module ApplicationHelper
  SUBJECT_NAMES = {
    "math" => "Math",
    "literature" => "Literature",
    "foreign_language" => "Foreign Language",
    "physics" => "Physics",
    "chemistry" => "Chemistry",
    "biology" => "Biology",
    "history" => "History",
    "geography" => "Geography",
    "civic_education" => "Civic Education"
  }.freeze

  LEVEL_LABELS = {
    "excellent" => "Excellent (≥ 8)",
    "good" => "Good (6 – 8)",
    "average" => "Average (4 – 6)",
    "poor" => "Poor (< 4)"
  }.freeze

  LEVEL_BADGE_CLASSES = {
    "excellent" => "bg-success",
    "good" => "bg-primary",
    "average" => "bg-warning text-dark",
    "poor" => "bg-danger"
  }.freeze

  LEVEL_COLORS = {
    "excellent" => "#198754",
    "good" => "#0d6efd",
    "average" => "#ffc107",
    "poor" => "#dc3545"
  }.freeze

  def subject_name(subject)
    SUBJECT_NAMES.fetch(subject.to_s) { subject.to_s.humanize }
  end

  def level_label(level, short: false)
    label = LEVEL_LABELS.fetch(level.to_s, level.to_s.humanize)
    short ? label.sub(/\s*\(.*\)\z/, "") : label
  end

  def level_badge_class(level)
    LEVEL_BADGE_CLASSES.fetch(level.to_s, "bg-secondary")
  end

  def score_badge(student, subject)
    score = student.score_for(subject)
    return tag.span("—", class: "text-muted") if score.nil?

    tag.span(format_score(score), class: "badge #{level_badge_class(student.score_level(subject))}")
  end

  def format_score(score)
    score.nil? ? "—" : number_with_precision(score, precision: 2, strip_insignificant_zeros: true)
  end
end

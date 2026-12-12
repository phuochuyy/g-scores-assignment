class StudentSerializer
  include Alba::Resource

  attributes :registration_number

  Student::SUBJECTS.each do |subject|
    attribute(subject) { |student| student.score_for(subject)&.to_f }
  end

  attributes :foreign_language_code

  attribute(:group_a_average) { |student| student.group_a_average&.to_f }
end

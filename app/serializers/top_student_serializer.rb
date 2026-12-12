class TopStudentSerializer
  include Alba::Resource

  attributes :registration_number

  attribute(:group_a_average) { |student| student.group_a_average&.to_f }

  Student::GROUP_A_SUBJECTS.each do |subject|
    attribute(subject) { |student| student.score_for(subject)&.to_f }
  end
end

class ReportsController < ApplicationController
  def statistics
    @statistics = StatisticsService.new.all_subjects_statistics
  end

  def top_students
    @top_students = StatisticsService.new.top_group_a_students
  end
end

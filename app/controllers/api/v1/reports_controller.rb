module Api
  module V1
    class ReportsController < BaseController
      def statistics
        render json: StatisticsService.new.all_subjects_statistics
      end

      def top_students
        render json: TopStudentSerializer.new(StatisticsService.new.top_group_a_students).serialize
      end
    end
  end
end

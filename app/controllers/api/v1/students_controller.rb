module Api
  module V1
    class StudentsController < BaseController
      def show
        registration_number = params[:registration_number].to_s.strip

        unless Student.valid_registration_number?(registration_number)
          return render json: { error: "Invalid registration number. It must be exactly 8 digits." },
                        status: :bad_request
        end

        student = Student.find_by(registration_number:)
        raise ActiveRecord::RecordNotFound, "No student found with registration number #{registration_number}" unless student

        render json: StudentSerializer.new(student).serialize
      end
    end
  end
end

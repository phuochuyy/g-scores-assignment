class StudentsController < ApplicationController
  def search
    registration_number = params[:registration_number].to_s.strip

    if registration_number.blank?
      redirect_to root_path, alert: "Please enter a registration number."
    elsif !Student.valid_registration_number?(registration_number)
      redirect_to root_path, alert: "The registration number must be exactly 8 digits."
    else
      redirect_to student_path(registration_number)
    end
  end

  def show
    registration_number = params[:registration_number].to_s.strip

    unless Student.valid_registration_number?(registration_number)
      return redirect_to root_path, alert: "Invalid registration number."
    end

    @student = Student.find_by(registration_number:)
    return if @student

    redirect_to root_path, alert: "No student found with registration number #{registration_number}."
  end
end

class EnglishizeAndHardenStudents < ActiveRecord::Migration[8.1]
  COLUMN_RENAMES = {
    sbd: :registration_number,
    toan: :math,
    ngu_van: :literature,
    ngoai_ngu: :foreign_language,
    vat_li: :physics,
    hoa_hoc: :chemistry,
    sinh_hoc: :biology,
    lich_su: :history,
    dia_li: :geography,
    gdcd: :civic_education,
    ma_ngoai_ngu: :foreign_language_code
  }.freeze

  SCORE_COLUMNS = %i[
    math literature foreign_language physics chemistry
    biology history geography civic_education
  ].freeze

  def change
    COLUMN_RENAMES.each { |from, to| rename_column :students, from, to }

    # decimal(3,2) caps values at 9.99, so a perfect score of 10 could not be stored.
    SCORE_COLUMNS.each do |column|
      reversible do |dir|
        dir.up   { change_column :students, column, :decimal, precision: 4, scale: 2 }
        dir.down { change_column :students, column, :decimal, precision: 3, scale: 2 }
      end
      add_check_constraint :students, "#{column} IS NULL OR (#{column} >= 0 AND #{column} <= 10)",
                           name: "students_#{column}_range"
    end

    add_check_constraint :students, "registration_number ~ '^[0-9]{8}$'",
                         name: "students_registration_number_format"

    # Supports the "top Group A students" ranking query.
    add_index :students, "(math + physics + chemistry) DESC",
              name: "index_students_on_group_a_total",
              where: "math IS NOT NULL AND physics IS NOT NULL AND chemistry IS NOT NULL"
  end
end

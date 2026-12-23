# == Schema Information
#
# Table name: taggings
#
#  id         :integer          not null, primary key
#  day_id     :integer          not null
#  tag_id     :integer          not null
#  featured   :boolean          not null
#  created_at :datetime
#  updated_at :datetime
#

class Tagging < ApplicationRecord
  belongs_to :tag
  belongs_to :day
  has_one :photo, through: :day, source: :photo_of_the_day
  validates :day_id, uniqueness: { scope: :tag_id }
end

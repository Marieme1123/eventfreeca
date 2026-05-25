class Event < ApplicationRecord
  belongs_to :user

  def is_free?
    price.nil? || price == 0
  end
end
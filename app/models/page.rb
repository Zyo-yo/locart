class Page < ApplicationRecord
  validates :slug, uniqueness: true, inclusion: { in: %w[about contact] }
  validates :title, presence: true, length: { maximum: 150 }
  validates :body, presence: true, length: { maximum: 10_000 }
end
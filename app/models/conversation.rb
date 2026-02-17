class Conversation < ApplicationRecord
	has_many :memberships, dependent: :destroy
	has_many :users, through: :memberships
	has_many :messages, dependent: :destroy

	def title
		name
	end
end

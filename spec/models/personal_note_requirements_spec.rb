require 'rails_helper'

RSpec.describe "Personal Note Requirements", type: :model do
  let(:user) { create(:user) }
  let(:school) { create(:school) }

  describe "Authentication requirements" do
    it "requires a user to create a personal note" do
      note = build(:personal_note, user: nil, school: school)
      expect(note).not_to be_valid
      expect(note.errors[:user]).to include("must exist")
    end

    it "requires a school to create a personal note" do
      note = build(:personal_note, user: user, school: nil)
      expect(note).not_to be_valid
      expect(note.errors[:school]).to include("must exist")
    end
  end

  describe "Default privacy settings" do
    it "creates private notes by default" do
      note = create(:personal_note, user: user, school: school)
      expect(note.public).to be false
      # Private notes without email addresses are allowed to have empty shared_with_emails
      expect(note.shared_with_emails).to eq([])
    end

    it "allows public notes when explicitly set" do
      note = create(:personal_note, :public, user: user, school: school)
      expect(note.public).to be true
      expect(note.shared_with_emails).to eq([])
    end
  end

  describe "Public note visibility" do
    let!(:public_note) { create(:personal_note, :public, user: user, school: school) }
    let!(:private_note) { create(:personal_note, :private, user: user, school: school) }

    it "allows public notes to be visible to everyone" do
      expect(PersonalNote.public_notes).to include(public_note)
      expect(PersonalNote.public_notes).not_to include(private_note)
    end

    it "allows private notes to be visible only to owner and shared users" do
      expect(PersonalNote.private_notes).to include(private_note)
      expect(PersonalNote.private_notes).not_to include(public_note)
    end
  end

  describe "Form defaults" do
    it "has public set to false by default" do
      note = PersonalNote.new
      expect(note.public).to be false
    end

    it "has empty shared_with_emails by default" do
      note = PersonalNote.new
      expect(note.shared_with_emails).to eq([])
    end
  end
end

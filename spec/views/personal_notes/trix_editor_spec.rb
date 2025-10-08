require 'rails_helper'

RSpec.describe "Personal Notes Trix Editor", type: :view do
  let(:user) { create(:user) }
  let(:school) { create(:school) }
  let(:personal_note) { build(:personal_note, school: school, user: user) }

  before do
    allow(view).to receive(:current_user).and_return(user)
    assign(:school, school)
    assign(:personal_note, personal_note)
  end

  describe "Trix editor rendering" do
    it "renders trix-editor element" do
      render template: "personal_notes/new"
      
      expect(rendered).to have_selector('trix-editor')
    end

    it "has proper form structure for rich text" do
      render template: "personal_notes/new"
      
      # Check for the hidden input that stores the rich text content
      expect(rendered).to have_selector('input[name="personal_note[text]"]', visible: false)
      
      # Check that the trix-editor is present (the input attribute might be different)
      expect(rendered).to have_selector('trix-editor')
    end

    it "has proper styling for the editor" do
      render template: "personal_notes/new"
      
      # Check that the editor has the proper class and styling
      expect(rendered).to have_selector('trix-editor.form-control')
    end
  end
end

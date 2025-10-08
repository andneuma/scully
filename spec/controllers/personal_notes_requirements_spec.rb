require 'rails_helper'

RSpec.describe PersonalNotesController, type: :controller do
  let(:user) { create(:user) }
  let(:school) { create(:school) }
  let(:personal_note) { create(:personal_note, user: user, school: school) }

  describe "Authentication requirements" do
    context "when user is not logged in" do
      it "redirects to login for new action" do
        get :new, params: { school_id: school.id }
        expect(response).to redirect_to(login_path)
      end

      it "redirects to login for create action" do
        post :create, params: { school_id: school.id, personal_note: { title: "Test" } }
        expect(response).to redirect_to(login_path)
      end

      it "redirects to login for edit action" do
        get :edit, params: { school_id: school.id, id: personal_note.id }
        expect(response).to redirect_to(login_path)
      end

      it "redirects to login for update action" do
        patch :update, params: { school_id: school.id, id: personal_note.id, personal_note: { title: "Updated" } }
        expect(response).to redirect_to(login_path)
      end

      it "redirects to login for destroy action" do
        delete :destroy, params: { school_id: school.id, id: personal_note.id }
        expect(response).to redirect_to(login_path)
      end
    end

    context "when user is logged in" do
      before { login_user(user) }

      it "allows access to new action" do
        get :new, params: { school_id: school.id }
        expect(response).to have_http_status(:success)
      end

      it "allows access to create action" do
        post :create, params: { 
          school_id: school.id, 
          personal_note: { 
            title: "Test Note", 
            text: "Test content", 
            public: false,
            shared_with_users: [2, 3]
          } 
        }
        expect(response).to redirect_to(school_path(school))
      end
    end
  end

  describe "Public note visibility" do
    let!(:public_note) { create(:personal_note, :public, user: user, school: school) }
    let!(:private_note) { create(:personal_note, :private, user: user, school: school) }

    context "when user is not logged in" do
      it "allows access to public notes" do
        get :show, params: { school_id: school.id, id: public_note.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to private notes" do
        get :show, params: { school_id: school.id, id: private_note.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end
    end

    context "when user is logged in" do
      before { login_user(user) }

      it "allows access to own notes" do
        get :show, params: { school_id: school.id, id: private_note.id }
        expect(response).to have_http_status(:success)
      end

      it "allows access to public notes" do
        get :show, params: { school_id: school.id, id: public_note.id }
        expect(response).to have_http_status(:success)
      end
    end
  end
end

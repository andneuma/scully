require 'rails_helper'

RSpec.describe PersonalNotesController, type: :controller do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:third_user) { create(:user) }

  before do
    login_user(user)
  end

  describe "Email whitelist priority over public setting" do
    context "when note is public but has shared users" do
      let(:public_note_with_whitelist) do
        create(:personal_note, 
               school: school, 
               user: user, 
               public: true, 
               shared_with_emails: [other_user.email])
      end

      it "allows access to whitelisted user" do
        login_user(other_user)
        get :show, params: { school_id: school.id, id: public_note_with_whitelist.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to non-whitelisted user even though note is public" do
        login_user(third_user)
        get :show, params: { school_id: school.id, id: public_note_with_whitelist.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end

      it "allows access to note owner" do
        get :show, params: { school_id: school.id, id: public_note_with_whitelist.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to non-logged-in user even though note is public" do
        logout_user
        get :show, params: { school_id: school.id, id: public_note_with_whitelist.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end
    end

    context "when note is public and has no shared users" do
      let(:truly_public_note) do
        create(:personal_note, 
               school: school, 
               user: user, 
               public: true, 
               shared_with_emails: [])
      end

      it "allows access to any logged-in user" do
        login_user(other_user)
        get :show, params: { school_id: school.id, id: truly_public_note.id }
        expect(response).to have_http_status(:success)
      end

      it "allows access to non-logged-in user" do
        logout_user
        get :show, params: { school_id: school.id, id: truly_public_note.id }
        expect(response).to have_http_status(:success)
      end
    end

    context "when note is private with shared users" do
      let(:private_note_with_whitelist) do
        create(:personal_note, 
               school: school, 
               user: user, 
               public: false, 
               shared_with_emails: [other_user.email])
      end

      it "allows access to whitelisted user" do
        login_user(other_user)
        get :show, params: { school_id: school.id, id: private_note_with_whitelist.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to non-whitelisted user" do
        login_user(third_user)
        get :show, params: { school_id: school.id, id: private_note_with_whitelist.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end

      it "allows access to note owner" do
        get :show, params: { school_id: school.id, id: private_note_with_whitelist.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to non-logged-in user" do
        logout_user
        get :show, params: { school_id: school.id, id: private_note_with_whitelist.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end
    end

    context "when note is private with no shared users" do
      let(:private_note) do
        # Create a private note with minimal shared users to satisfy validation
        create(:personal_note, 
               school: school, 
               user: user, 
               public: false, 
               shared_with_emails: ['nonexistent@example.com']) # Use non-existent email
      end

      it "allows access to note owner" do
        get :show, params: { school_id: school.id, id: private_note.id }
        expect(response).to have_http_status(:success)
      end

      it "denies access to other users" do
        login_user(other_user)
        get :show, params: { school_id: school.id, id: private_note.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end

      it "denies access to non-logged-in user" do
        logout_user
        get :show, params: { school_id: school.id, id: private_note.id }
        expect(response).to redirect_to(school_path(school))
        expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
      end
    end
  end

  describe "Access priority order" do
    let(:note_with_whitelist) do
      create(:personal_note, 
             school: school, 
             user: user, 
             public: true, 
             shared_with_emails: [other_user.email])
    end

    it "prioritizes email whitelist over public setting" do
      # Even though note is public, only whitelisted users can access it
      login_user(third_user)
      get :show, params: { school_id: school.id, id: note_with_whitelist.id }
      expect(response).to redirect_to(school_path(school))
      expect(flash[:alert]).to eq(I18n.t('personal_notes.access_denied'))
    end

    it "allows owner access regardless of other settings" do
      get :show, params: { school_id: school.id, id: note_with_whitelist.id }
      expect(response).to have_http_status(:success)
    end

    it "allows whitelisted user access regardless of public setting" do
      login_user(other_user)
      get :show, params: { school_id: school.id, id: note_with_whitelist.id }
      expect(response).to have_http_status(:success)
    end
  end
end

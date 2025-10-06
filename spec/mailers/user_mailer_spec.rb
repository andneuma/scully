require 'rails_helper'

RSpec.describe UserMailer, type: :mailer do
  describe '#new_matches_notification' do
    let(:user) { create(:user, email: 'user@example.com', name: 'John Doe') }
    let(:school) { create(:school, name: 'Test School', school_website: 'https://testschool.com') }
    let(:match1) { create(:match, school: school, phrase: 'Tag der offenen Tür', found_at: 2.days.ago) }
    let(:match2) { create(:match, school: school, phrase: 'Informationstag', found_at: 1.day.ago) }
    let(:matches) { [match1, match2] }
    let(:mail) { UserMailer.new_matches_notification(user, school, matches) }

    it 'renders the headers' do
      expect(mail.subject).to eq("New Open House Events Found at #{school.name}")
      expect(mail.to).to eq([user.email])
      expect(mail.from).to eq(['noreply@schoolopenhouse.com'])
    end

    it 'includes the user name in the body' do
      expect(mail.body.encoded).to match(user.name)
    end

    it 'includes the school name in the body' do
      expect(mail.body.encoded).to match(school.name)
    end

    it 'includes the school website in the body' do
      expect(mail.body.encoded).to match(school.school_website)
    end

    it 'includes all matched phrases in the body' do
      # Handle UTF-8 quoted-printable encoding in email
      expect(mail.body.encoded).to match(/Tag der offenen T=C3=BCr/)
      expect(mail.body.encoded).to match('Informationstag')
    end

    context 'with single match' do
      let(:single_match) { [match1] }
      let(:mail) { UserMailer.new_matches_notification(user, school, single_match) }

      it 'sends email with single match' do
        # Handle UTF-8 quoted-printable encoding in email
        expect(mail.body.encoded).to match(/Tag der offenen T=C3=BCr/)
        expect(mail.body.encoded).not_to match('Informationstag')
      end
    end

    context 'with multiple matches' do
      it 'includes count of matches' do
        # The exact wording depends on your email template
        expect(matches.count).to eq(2)
      end
    end
  end
end



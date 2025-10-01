require 'rails_helper'

RSpec.describe NotificationService do
  describe '.notify_users_of_new_matches' do
    let(:school) { create(:school) }
    let(:user1) { create(:user) }
    let(:user2) { create(:user) }
    let(:match1) { create(:match, school: school, notified: false) }
    let(:match2) { create(:match, school: school, notified: false) }

    before do
      user1.subscribe_to(school)
      user2.subscribe_to(school)
    end

    context 'when there are unnotified matches' do
      before do
        match1
        match2
      end

      it 'sends emails to subscribed users' do
        expect {
          described_class.notify_users_of_new_matches
        }.to change { ActionMailer::Base.deliveries.count }.by(2)
      end

      it 'marks matches as notified' do
        described_class.notify_users_of_new_matches
        expect(match1.reload.notified).to be true
        expect(match2.reload.notified).to be true
      end

      it 'sends notification to each subscribed user' do
        mailer_double = double('mailer')
        allow(mailer_double).to receive(:deliver_now)
        
        expect(UserMailer).to receive(:new_matches_notification)
          .with(user1, school, [match1, match2])
          .and_return(mailer_double)
        
        expect(UserMailer).to receive(:new_matches_notification)
          .with(user2, school, [match1, match2])
          .and_return(mailer_double)
        
        described_class.notify_users_of_new_matches
      end
    end

    context 'when there are no unnotified matches' do
      before do
        create(:match, school: school, notified: true)
      end

      it 'does not send any emails' do
        expect {
          described_class.notify_users_of_new_matches
        }.not_to change { ActionMailer::Base.deliveries.count }
      end
    end

    context 'when school has no subscribers' do
      let(:school_without_subscribers) { create(:school) }
      let(:match) { create(:match, school: school_without_subscribers, notified: false) }

      before { match }

      it 'does not send any emails' do
        expect {
          described_class.notify_users_of_new_matches
        }.not_to change { ActionMailer::Base.deliveries.count }
      end

      it 'does not mark match as notified' do
        described_class.notify_users_of_new_matches
        expect(match.reload.notified).to be false
      end
    end

    context 'when email delivery fails' do
      before do
        match1
        allow(UserMailer).to receive(:new_matches_notification).and_raise(StandardError.new("Email error"))
      end

      it 'handles the error gracefully' do
        expect {
          described_class.notify_users_of_new_matches
        }.not_to raise_error
      end
    end

    context 'with multiple schools' do
      let(:school2) { create(:school) }
      let(:match_school2) { create(:match, school: school2, notified: false) }

      before do
        match1
        match_school2
        user1.subscribe_to(school2)
      end

      it 'groups matches by school' do
        mailer_double = double('mailer')
        allow(mailer_double).to receive(:deliver_now)
        
        expect(UserMailer).to receive(:new_matches_notification)
          .with(user1, school, [match1])
          .and_return(mailer_double)
        
        expect(UserMailer).to receive(:new_matches_notification)
          .with(user2, school, [match1])
          .and_return(mailer_double)
        
        expect(UserMailer).to receive(:new_matches_notification)
          .with(user1, school2, [match_school2])
          .and_return(mailer_double)
        
        described_class.notify_users_of_new_matches
      end
    end
  end

  describe '.send_test_notification' do
    let(:user) { create(:user) }
    let(:school) { create(:school) }

    it 'sends a test notification email' do
      expect {
        described_class.send_test_notification(user, school)
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it 'creates a test match object' do
      mailer_double = double('mailer')
      allow(mailer_double).to receive(:deliver_now)
      
      expect(UserMailer).to receive(:new_matches_notification) do |u, s, matches|
        expect(u).to eq(user)
        expect(s).to eq(school)
        expect(matches.first).to be_a(Match)
        expect(matches.first.phrase).to eq("Tag der offenen Tür")
        expect(matches.first.notified).to be false
        mailer_double
      end
      
      described_class.send_test_notification(user, school)
    end
  end
end



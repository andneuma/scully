class CreateCommentVotes < ActiveRecord::Migration[8.0]
  def change
    create_table :comment_votes do |t|
      t.references :comment, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :vote_type, null: false # 1 for thumbs up, -1 for thumbs down

      t.timestamps
    end
    
    add_index :comment_votes, [:comment_id, :user_id], unique: true
  end
end

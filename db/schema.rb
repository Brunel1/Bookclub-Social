# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 26) do
  create_table "activity_logs", force: :cascade do |t|
    t.string "action", null: false
    t.datetime "created_at", null: false
    t.text "details"
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id"
    t.index ["user_id"], name: "index_activity_logs_on_user_id"
  end

  create_table "badges", force: :cascade do |t|
    t.string "condition_type"
    t.integer "condition_value"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "icon_url"
    t.boolean "is_seasonal", default: false
    t.string "name", null: false
    t.string "season"
    t.datetime "updated_at", null: false
    t.integer "year"
  end

  create_table "book_clubs", force: :cascade do |t|
    t.integer "club_level", default: 1
    t.integer "club_xp", default: 0
    t.datetime "created_at", null: false
    t.integer "creator_id", null: false
    t.text "description"
    t.integer "max_members", default: 20
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_book_clubs_on_creator_id"
  end

  create_table "book_suggestions", force: :cascade do |t|
    t.integer "book_club_id", null: false
    t.integer "book_id", null: false
    t.datetime "created_at", null: false
    t.text "reason"
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_club_id"], name: "index_book_suggestions_on_book_club_id"
    t.index ["book_id"], name: "index_book_suggestions_on_book_id"
    t.index ["user_id"], name: "index_book_suggestions_on_user_id"
  end

  create_table "bookmarks", force: :cascade do |t|
    t.integer "book_id", null: false
    t.datetime "created_at", null: false
    t.text "note"
    t.integer "page_number"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_id"], name: "index_bookmarks_on_book_id"
    t.index ["user_id", "book_id"], name: "index_bookmarks_on_user_id_and_book_id"
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "books", force: :cascade do |t|
    t.string "author", null: false
    t.string "cover_url"
    t.datetime "created_at", null: false
    t.string "genre"
    t.string "isbn"
    t.integer "publication_year"
    t.text "synopsis"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["isbn"], name: "index_books_on_isbn", unique: true
  end

  create_table "chapter_comments", force: :cascade do |t|
    t.integer "chapter_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["chapter_id"], name: "index_chapter_comments_on_chapter_id"
    t.index ["user_id"], name: "index_chapter_comments_on_user_id"
  end

  create_table "chapters", force: :cascade do |t|
    t.integer "book_id", null: false
    t.integer "chapter_number", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["book_id"], name: "index_chapters_on_book_id"
  end

  create_table "club_event_participants", force: :cascade do |t|
    t.integer "club_event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["club_event_id"], name: "index_club_event_participants_on_club_event_id"
    t.index ["user_id"], name: "index_club_event_participants_on_user_id"
  end

  create_table "club_events", force: :cascade do |t|
    t.integer "book_club_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "event_date", null: false
    t.string "location"
    t.integer "max_participants"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["book_club_id"], name: "index_club_events_on_book_club_id"
  end

  create_table "club_messages", force: :cascade do |t|
    t.integer "book_club_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_club_id"], name: "index_club_messages_on_book_club_id"
    t.index ["created_at"], name: "index_club_messages_on_created_at"
    t.index ["user_id"], name: "index_club_messages_on_user_id"
  end

  create_table "custom_quiz_questions", force: :cascade do |t|
    t.string "correct_answer", null: false
    t.datetime "created_at", null: false
    t.integer "custom_quiz_id", null: false
    t.string "option_a", null: false
    t.string "option_b", null: false
    t.string "option_c", null: false
    t.string "option_d", null: false
    t.text "question", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_quiz_id"], name: "index_custom_quiz_questions_on_custom_quiz_id"
  end

  create_table "custom_quizzes", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "difficulty", default: 1
    t.boolean "is_public", default: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_custom_quizzes_on_user_id"
  end

  create_table "daily_challenges", force: :cascade do |t|
    t.string "challenge_type"
    t.datetime "created_at", null: false
    t.date "date"
    t.text "description"
    t.integer "target_value"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "xp_reward"
    t.index ["challenge_type"], name: "index_daily_challenges_on_challenge_type"
    t.index ["date"], name: "index_daily_challenges_on_date"
  end

  create_table "follows", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "follower_id", null: false
    t.integer "following_id", null: false
    t.datetime "updated_at", null: false
    t.index ["follower_id"], name: "index_follows_on_follower_id"
    t.index ["following_id"], name: "index_follows_on_following_id"
  end

  create_table "friend_challenges", force: :cascade do |t|
    t.integer "challenged_id", null: false
    t.integer "challenger_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date"
    t.string "status", default: "pending"
    t.integer "target_books"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["challenged_id"], name: "index_friend_challenges_on_challenged_id"
    t.index ["challenger_id"], name: "index_friend_challenges_on_challenger_id"
  end

  create_table "friendships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "friend_id", null: false
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["friend_id"], name: "index_friendships_on_friend_id"
    t.index ["status"], name: "index_friendships_on_status"
    t.index ["user_id", "friend_id"], name: "index_friendships_on_user_id_and_friend_id", unique: true
    t.index ["user_id"], name: "index_friendships_on_user_id"
  end

  create_table "genre_discussion_messages", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.integer "genre_discussion_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["genre_discussion_id"], name: "index_genre_discussion_messages_on_genre_discussion_id"
    t.index ["user_id"], name: "index_genre_discussion_messages_on_user_id"
  end

  create_table "genre_discussions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "creator_id", null: false
    t.text "description"
    t.string "genre", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_genre_discussions_on_creator_id"
  end

  create_table "hidden_achievements", force: :cascade do |t|
    t.string "condition_type", null: false
    t.integer "condition_value", default: 1
    t.datetime "created_at", null: false
    t.text "description"
    t.string "icon", default: "🏆"
    t.boolean "is_hidden", default: true
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "xp_reward", default: 100
  end

  create_table "memberships", force: :cascade do |t|
    t.integer "book_club_id", null: false
    t.datetime "created_at", null: false
    t.datetime "joined_at"
    t.string "role", default: "member"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_club_id"], name: "index_memberships_on_book_club_id"
    t.index ["user_id", "book_club_id"], name: "index_memberships_on_user_id_and_book_club_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "read_at"
    t.integer "recipient_id", null: false
    t.integer "sender_id", null: false
    t.datetime "updated_at", null: false
    t.index ["recipient_id"], name: "index_messages_on_recipient_id"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "quiz_attempts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "played_at"
    t.integer "score", null: false
    t.integer "total_questions", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_quiz_attempts_on_user_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.string "author"
    t.integer "book_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_id"], name: "index_quotes_on_book_id"
  end

  create_table "reading_list_items", force: :cascade do |t|
    t.integer "book_id", null: false
    t.datetime "created_at", null: false
    t.integer "position"
    t.integer "reading_list_id", null: false
    t.datetime "updated_at", null: false
    t.index ["book_id"], name: "index_reading_list_items_on_book_id"
    t.index ["reading_list_id"], name: "index_reading_list_items_on_reading_list_id"
  end

  create_table "reading_lists", force: :cascade do |t|
    t.string "color", default: "#667eea"
    t.datetime "created_at", null: false
    t.text "description"
    t.boolean "is_public", default: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_reading_lists_on_user_id"
  end

  create_table "readings", force: :cascade do |t|
    t.integer "book_club_id", null: false
    t.integer "book_id", null: false
    t.datetime "created_at", null: false
    t.date "end_date"
    t.date "start_date"
    t.string "status", default: "planned"
    t.datetime "updated_at", null: false
    t.index ["book_club_id"], name: "index_readings_on_book_club_id"
    t.index ["book_id"], name: "index_readings_on_book_id"
  end

  create_table "review_comments", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.integer "review_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["review_id", "created_at"], name: "index_review_comments_on_review_id_and_created_at"
    t.index ["review_id"], name: "index_review_comments_on_review_id"
    t.index ["user_id"], name: "index_review_comments_on_user_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.integer "book_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "likes", default: 0
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_id"], name: "index_reviews_on_book_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "suggestion_votes", force: :cascade do |t|
    t.integer "book_suggestion_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.string "vote_type", default: "up"
    t.index ["book_suggestion_id"], name: "index_suggestion_votes_on_book_suggestion_id"
    t.index ["user_id"], name: "index_suggestion_votes_on_user_id"
  end

  create_table "user_badges", force: :cascade do |t|
    t.integer "badge_id", null: false
    t.datetime "created_at", null: false
    t.datetime "earned_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["badge_id"], name: "index_user_badges_on_badge_id"
    t.index ["user_id", "badge_id"], name: "index_user_badges_on_user_id_and_badge_id", unique: true
    t.index ["user_id"], name: "index_user_badges_on_user_id"
  end

  create_table "user_books", force: :cascade do |t|
    t.integer "book_id", null: false
    t.datetime "created_at", null: false
    t.integer "rating"
    t.text "review"
    t.string "status", default: "to_read"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["book_id"], name: "index_user_books_on_book_id"
    t.index ["user_id", "book_id"], name: "index_user_books_on_user_id_and_book_id", unique: true
    t.index ["user_id"], name: "index_user_books_on_user_id"
  end

  create_table "user_challenges", force: :cascade do |t|
    t.boolean "completed", default: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "progress", default: 0
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "weekly_challenge_id", null: false
    t.index ["user_id"], name: "index_user_challenges_on_user_id"
    t.index ["weekly_challenge_id"], name: "index_user_challenges_on_weekly_challenge_id"
  end

  create_table "user_hidden_achievements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "hidden_achievement_id", null: false
    t.datetime "unlocked_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["hidden_achievement_id"], name: "index_user_hidden_achievements_on_hidden_achievement_id"
    t.index ["user_id"], name: "index_user_hidden_achievements_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar_url"
    t.integer "best_streak", default: 0
    t.text "bio"
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "created_at", null: false
    t.integer "current_streak", default: 0
    t.string "email", null: false
    t.boolean "email_confirmed", default: false
    t.date "last_reading_date"
    t.integer "level", default: 1
    t.integer "monthly_reading_goal", default: 2
    t.string "password_digest", null: false
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.boolean "two_factor_enabled", default: false
    t.string "two_factor_secret"
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.integer "xp", default: 0
    t.integer "yearly_reading_goal", default: 24
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token"
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "weekly_challenges", force: :cascade do |t|
    t.string "challenge_type", default: "reading"
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.date "end_date"
    t.boolean "is_active", default: true
    t.date "start_date"
    t.integer "target_value", default: 1
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "xp_reward", default: 50
  end

  add_foreign_key "activity_logs", "users"
  add_foreign_key "book_clubs", "users", column: "creator_id"
  add_foreign_key "book_suggestions", "book_clubs"
  add_foreign_key "book_suggestions", "books"
  add_foreign_key "book_suggestions", "users"
  add_foreign_key "chapter_comments", "chapters"
  add_foreign_key "chapter_comments", "users"
  add_foreign_key "chapters", "books"
  add_foreign_key "club_event_participants", "club_events"
  add_foreign_key "club_event_participants", "users"
  add_foreign_key "club_events", "book_clubs"
  add_foreign_key "custom_quiz_questions", "custom_quizzes"
  add_foreign_key "custom_quizzes", "users"
  add_foreign_key "friendships", "users"
  add_foreign_key "friendships", "users", column: "friend_id"
  add_foreign_key "genre_discussion_messages", "genre_discussions"
  add_foreign_key "genre_discussion_messages", "users"
  add_foreign_key "genre_discussions", "users", column: "creator_id"
  add_foreign_key "memberships", "book_clubs"
  add_foreign_key "memberships", "users"
  add_foreign_key "messages", "users", column: "recipient_id"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "quiz_attempts", "users"
  add_foreign_key "quotes", "books"
  add_foreign_key "reading_list_items", "books"
  add_foreign_key "reading_list_items", "reading_lists"
  add_foreign_key "reading_lists", "users"
  add_foreign_key "readings", "book_clubs"
  add_foreign_key "readings", "books"
  add_foreign_key "review_comments", "reviews"
  add_foreign_key "review_comments", "users"
  add_foreign_key "reviews", "books"
  add_foreign_key "reviews", "users"
  add_foreign_key "suggestion_votes", "book_suggestions"
  add_foreign_key "suggestion_votes", "users"
  add_foreign_key "user_badges", "badges"
  add_foreign_key "user_badges", "users"
  add_foreign_key "user_books", "books"
  add_foreign_key "user_books", "users"
  add_foreign_key "user_challenges", "users"
  add_foreign_key "user_challenges", "weekly_challenges"
  add_foreign_key "user_hidden_achievements", "hidden_achievements"
  add_foreign_key "user_hidden_achievements", "users"
end

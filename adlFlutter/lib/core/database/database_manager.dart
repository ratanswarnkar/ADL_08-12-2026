import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Centralized database manager for the entire app
/// All database initialization and table creation happens here
class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();
  factory DatabaseManager() => _instance;
  DatabaseManager._internal();

  static const String _databaseName = 'a_chat.db';
  // NOTE: v57 - users.level for profile user level
  static const int _targetDatabaseVersion = 58;

  Database? _database;

  /// Get the database instance (initializes if needed)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    debugPrint('[DatabaseManager] Initializing database...');
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _targetDatabaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        final version = await db.getVersion();
        debugPrint(
          '[DatabaseManager] Database opened, current version: $version, target version: $_targetDatabaseVersion',
        );
        await _ensureEcomConfigTableExists(db);
      },
    );
  }

  /// Create all tables on first install
  Future<void> _onCreate(Database db, int version) async {
    debugPrint('[DatabaseManager] Creating database tables...');

    // Create users table (for auth)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        userid TEXT,
        username TEXT,
        email TEXT UNIQUE,
        name TEXT,
        phone TEXT,
        gender TEXT,
        dob TEXT,
        age TEXT,
        avatar_url TEXT,
        interested_in TEXT,
        content_language TEXT,
        education TEXT,
        spoken_language TEXT,
        fcm_token TEXT,
        status INTEGER,
        email_verified_at TEXT,
        created_at TEXT,
        updated_at TEXT,
        followers INTEGER,
        following INTEGER,
        visitors INTEGER,
        user_setting TEXT,
        question_answers TEXT,
        user_specis TEXT,
        user_location TEXT,
        posts TEXT,
        verify_audio_url TEXT,
        online_status INTEGER,
        is_verified INTEGER,
        rashi TEXT,
        last_call_match TEXT,
        my_room TEXT,
        my_agency TEXT,
        seller_profile TEXT,
        all_applied_effect TEXT,
        vip_level_id INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1,
        is_allow_coin_seller INTEGER DEFAULT 0,
        family_id INTEGER,
        is_room_join INTEGER,
        superbeans INTEGER DEFAULT 0
      )
    ''');

    // Create app_config table (for settings)
    await db.execute('''
      CREATE TABLE app_config (
        id INTEGER PRIMARY KEY,
        privacy_policy TEXT,
        terms TEXT,
        child_policy TEXT,
        about TEXT,
        play_store_url TEXT,
        family_create_cost INTEGER,
        status INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Create app_key_value table (for FCM token, etc.)
    await db.execute('''
      CREATE TABLE app_key_value (
        key TEXT PRIMARY KEY,
        value TEXT,
        updated_at TEXT
      )
    ''');

    // Create interests table
    await db.execute('''
      CREATE TABLE interests (
        id INTEGER PRIMARY KEY,
        interest_name TEXT
      )
    ''');

    // Create occupations table
    await db.execute('''
      CREATE TABLE occupations (
        id INTEGER PRIMARY KEY,
        name TEXT,
        slug TEXT,
        status INTEGER
      )
    ''');

    // Create education table
    await db.execute('''
      CREATE TABLE education (
        id INTEGER PRIMARY KEY,
        name TEXT,
        slug TEXT,
        status INTEGER
      )
    ''');

    // Create languages table
    await db.execute('''
      CREATE TABLE languages (
        id INTEGER PRIMARY KEY,
        name TEXT,
        slug TEXT,
        status INTEGER
      )
    ''');

    // Create avatars table
    await db.execute('''
      CREATE TABLE avatars (
        id INTEGER PRIMARY KEY,
        avatar_url TEXT,
        type TEXT,
        created_at TEXT
      )
    ''');

    // Create countries table
    await db.execute('''
      CREATE TABLE countries (
        id INTEGER PRIMARY KEY,
        name TEXT,
        region TEXT,
        timezone_name TEXT,
        timezone_offset TEXT,
        country_code TEXT,
        iso TEXT,
        image TEXT,
        phone_length INTEGER
      )
    ''');

    // Create profile_questions table
    await db.execute('''
      CREATE TABLE profile_questions (
        question_id INTEGER PRIMARY KEY,
        question TEXT
      )
    ''');

    // Create profile_question_options table
    await db.execute('''
      CREATE TABLE profile_question_options (
        option_id INTEGER PRIMARY KEY,
        question_id INTEGER,
        option_text TEXT,
        sort_order INTEGER,
        FOREIGN KEY (question_id) REFERENCES profile_questions(question_id)
      )
    ''');

    // Create universities table
    await db.execute('''
      CREATE TABLE universities (
        id INTEGER PRIMARY KEY,
        university_name TEXT,
        status INTEGER,
        state_id INTEGER
      )
    ''');

    // Create tags table
    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY,
        name TEXT
      )
    ''');

    // Create room_types table
    await db.execute('''
      CREATE TABLE room_types (
        id INTEGER PRIMARY KEY,
        name TEXT,
        image TEXT,
        unlock_level INTEGER,
        status INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE room_themes (
        id INTEGER PRIMARY KEY,
        name TEXT,
        image TEXT,
        unlock_level INTEGER,
        status INTEGER
      )
    ''');

    // Create call_connected_requirements table
    await db.execute('''
      CREATE TABLE call_connected_requirements (
        id INTEGER PRIMARY KEY,
        type TEXT,
        min_quantity INTEGER,
        status INTEGER
      )
    ''');

    // Create personality_tests table
    await db.execute('''
      CREATE TABLE personality_tests (
        id INTEGER PRIMARY KEY,
        title TEXT,
        image TEXT,
        description TEXT,
        status INTEGER,
        created_at TEXT
      )
    ''');

    // Create test_results table for local caching
    await db.execute('''
      CREATE TABLE test_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        test_id INTEGER NOT NULL,
        result_label TEXT,
        result_data TEXT NOT NULL,
        created_at TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        image TEXT,
        UNIQUE(user_id, test_id) ON CONFLICT REPLACE
      )
    ''');

    // Create splash_imgs table
    await db.execute('''
      CREATE TABLE splash_imgs (
        id INTEGER PRIMARY KEY,
        image TEXT,
        status INTEGER,
        created_at TEXT
      )
    ''');

    // Create voice_texts table
    await db.execute('''
      CREATE TABLE voice_texts (
        id INTEGER PRIMARY KEY,
        sentence TEXT,
        status INTEGER,
        created_at TEXT
      )
    ''');

    // Create profile_backgrounds table
    await db.execute('''
      CREATE TABLE profile_backgrounds (
        id INTEGER PRIMARY KEY,
        url TEXT,
        status INTEGER,
        created_at TEXT
      )
    ''');

    // Create home_banners table
    await db.execute('''
      CREATE TABLE home_banners (
        id INTEGER PRIMARY KEY,
        type TEXT,
        title TEXT,
        description TEXT,
        image TEXT,
        image_public_id TEXT,
        redirect_id INTEGER,
        status INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Create avatar_history table for storing user's avatar change history
    await db.execute('''
      CREATE TABLE avatar_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        avatar_url TEXT NOT NULL,
        avatar_type TEXT NOT NULL DEFAULT 'preset', -- 'preset', 'uploaded', 'gif'
        created_at TEXT NOT NULL,
        is_active INTEGER DEFAULT 0, -- 1 if this is the current avatar
        UNIQUE(user_id, avatar_url) ON CONFLICT REPLACE
      )
    ''');

    // Create voice_test_questions table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS voice_test_questions (
            id INTEGER PRIMARY KEY,
            question TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');

    // Create voice_test_question_options table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS voice_test_question_options (
            id INTEGER PRIMARY KEY,
            question_id INTEGER,
            option TEXT,
            status INTEGER,
            created_at TEXT,
            FOREIGN KEY (question_id) REFERENCES voice_test_questions (id)
          )
        ''');

    // Add this in _onCreate() after voice_test_question_options table:
    await db.execute('''
        CREATE TABLE voice_match_users (
          id INTEGER PRIMARY KEY,
          json TEXT,
          created_at TEXT,
          updated_at TEXT,
          is_deleted INTEGER DEFAULT 0
        )
      ''');

    await db.execute('''
        CREATE TABLE user_analytics (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL UNIQUE,
          analytics_data TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

    await db.execute('''
        CREATE TABLE info_descriptions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          description_type TEXT NOT NULL,
          title TEXT,
          content TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

    // Create posts table for home feed data
    await db.execute('''
      CREATE TABLE posts (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        timeline_key TEXT,
        json TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_deleted INTEGER DEFAULT 0,
        is_pinned INTEGER DEFAULT 0
      )
    ''');

    // Create timeline_meta table for pagination and sync metadata
    await db.execute('''
      CREATE TABLE timeline_meta (
        timeline_key TEXT PRIMARY KEY,
        snapshot_id TEXT,
        next_cursor TEXT,
        last_fetched_at TEXT
      )
    ''');

    // Create live_rooms table for party live rooms
    await db.execute('''
      CREATE TABLE live_rooms (
        id INTEGER PRIMARY KEY,
        json TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_deleted INTEGER DEFAULT 0
      )
    ''');

    // Create conversations table for one-on-one chats
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        participant1_id INTEGER NOT NULL,
        participant2_id INTEGER NOT NULL,
        last_message_id TEXT,
        last_message_text TEXT,
        last_message_at TEXT,
        unread_count INTEGER DEFAULT 0,
        is_archived INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        metadata TEXT
      )
    ''');

    // Create messages table for chat messages
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        sender_id INTEGER NOT NULL,
        recipient_id INTEGER NOT NULL,
        type TEXT NOT NULL DEFAULT 'text',
        content TEXT NOT NULL,
        delivery_state TEXT NOT NULL DEFAULT 'sending',
        timestamp TEXT NOT NULL,
        delivered_at TEXT,
        read_at TEXT,
        is_read INTEGER DEFAULT 0,
        reaction_count INTEGER DEFAULT 0,
        sender_avatar_url TEXT,
        sender_name TEXT,
        media_url TEXT,
        thumbnail_url TEXT,
        file_name TEXT,
        file_size INTEGER,
        mime_type TEXT,
        reply_to_message_id TEXT,
        metadata TEXT,
        retry_count INTEGER DEFAULT 0,
        error_message TEXT,
        sequence_number INTEGER
      )
    ''');

    // Create indexes for efficient queries
    await db.execute('''
      CREATE INDEX idx_messages_conversation_id ON messages(conversation_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_messages_timestamp ON messages(timestamp DESC)
    ''');
    await db.execute('''
      CREATE INDEX idx_messages_sender_id ON messages(sender_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_messages_recipient_id ON messages(recipient_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_conversations_participants ON conversations(participant1_id, participant2_id)
    ''');

    // Create presence table for online/offline status
    await db.execute('''
      CREATE TABLE user_presence (
        user_id INTEGER PRIMARY KEY,
        status TEXT NOT NULL DEFAULT 'offline',
        last_seen_at TEXT,
        updated_at TEXT NOT NULL,
        metadata TEXT
      )
    ''');

    await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_categories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

    // Create gift_subcategories table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_subcategories (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES gift_categories (id) ON DELETE CASCADE
          )
        ''');

    // Create gifts table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS gifts (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            subcategory_id INTEGER,
            name TEXT NOT NULL,
            icon TEXT,
            thumbnail_image TEXT NOT NULL,
            animation TEXT,
            coin_value INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES gift_categories (id) ON DELETE CASCADE,
            FOREIGN KEY (subcategory_id) REFERENCES gift_subcategories (id) ON DELETE SET NULL
          )
        ''');

    // Create indexes for better query performance
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_categories_sort_order ON gift_categories(sort_order ASC)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_subcategories_category_id ON gift_subcategories(category_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_subcategories_sort_order ON gift_subcategories(sort_order ASC)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_category_id ON gifts(category_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_subcategory_id ON gifts(subcategory_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_coin_value ON gifts(coin_value ASC)
        ''');

    // Create gift_combos table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_combos (
            id INTEGER PRIMARY KEY,
            combo_name TEXT NOT NULL,
            combo_count INTEGER NOT NULL,
            description TEXT,
            is_active INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

    // Create room_gift_categories table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gift_categories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

    // Create room_gift_subcategories table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gift_subcategories (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES room_gift_categories (id) ON DELETE CASCADE
          )
        ''');

    // Create room_gifts table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gifts (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            subcategory_id INTEGER,
            name TEXT NOT NULL,
            icon TEXT,
            thumbnail_image TEXT NOT NULL,
            animation TEXT,
            coin_value INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES room_gift_categories (id) ON DELETE CASCADE,
            FOREIGN KEY (subcategory_id) REFERENCES room_gift_subcategories (id) ON DELETE SET NULL
          )
        ''');

    // Create indexes for room gifts
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_categories_sort_order ON room_gift_categories(sort_order ASC)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_subcategories_category_id ON room_gift_subcategories(category_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_subcategories_sort_order ON room_gift_subcategories(sort_order ASC)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_category_id ON room_gifts(category_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_subcategory_id ON room_gifts(subcategory_id)
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_coin_value ON room_gifts(coin_value ASC)
        ''');

    // Create diamond packages table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS diamond_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            diamonds INTEGER NOT NULL,
            bonus_diamonds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_diamond_packages_diamonds ON diamond_packages(diamonds ASC)
        ''');

    // Create gold packages table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS gold_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            golds INTEGER NOT NULL,
            bonus_golds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
    await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gold_packages_golds ON gold_packages(golds ASC)
        ''');

    // Create wallet table
    await db.execute('''
          CREATE TABLE IF NOT EXISTS wallet (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL UNIQUE,
            diamonds INTEGER DEFAULT 0,
            gold INTEGER DEFAULT 0,
            last_updated TEXT DEFAULT CURRENT_TIMESTAMP
          )
        ''');

    // Create gift_transactions table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS gift_transactions (
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL,
        gift_id INTEGER NOT NULL,
        diamonds_used INTEGER NOT NULL,
        is_availble INTEGER DEFAULT 1,
        validity INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (gift_id) REFERENCES gifts (id) ON DELETE SET NULL
      )
    ''');

    // Create family_tasks table for family config tasks
    await db.execute('''
          CREATE TABLE IF NOT EXISTS family_tasks (
            id INTEGER PRIMARY KEY,
            task_name TEXT,
            task_type TEXT,
            progress_required INTEGER,
            exp_reward INTEGER,
            coin_reward INTEGER,
            coin_to_exp_rule TEXT,
            extra_rule TEXT,
            task_limit TEXT,
            created_at TEXT
          )
        ''');

    // Create indexes for gift_transactions
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_user_id ON gift_transactions(user_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_gift_id ON gift_transactions(gift_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_created_at ON gift_transactions(created_at DESC)
    ''');

    // Add these indexes in _onCreate() after all table creations:
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_diamond_packages_diamonds ON diamond_packages(diamonds ASC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_user_id ON gift_transactions(user_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_gift_id ON gift_transactions(gift_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_gift_transactions_created_at ON gift_transactions(created_at DESC)
    ''');

    // Create vip_levels table
    await db.execute('''
        CREATE TABLE vip_levels (
          id INTEGER PRIMARY KEY,
          level_name TEXT NOT NULL,
          level_image TEXT,
          level_bg TEXT,
          availble_privillages TEXT,
          status INTEGER DEFAULT 1,
          validity INTEGER,
          validity_type TEXT,
          amount INTEGER,
          created_at TEXT
        )
      ''');

    // Create vip_level_identification table
    await db.execute('''
      CREATE TABLE vip_level_identification (
        id INTEGER PRIMARY KEY,
        level_id INTEGER NOT NULL,
        identification_name TEXT NOT NULL,
        identification_image TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT,
        FOREIGN KEY (level_id) REFERENCES vip_levels(id) ON DELETE CASCADE
      )
    ''');

    // Create vip_level_privileges table
    await db.execute('''
      CREATE TABLE vip_level_privileges (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_vip_level_identification_level_id ON vip_level_identification(level_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_vip_levels_status ON vip_levels(status)
    ''');
    await db.execute('''
      CREATE INDEX idx_vip_level_privileges_status ON vip_level_privileges(status)
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS payment_type (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL,
      description TEXT,
      status INTEGER NOT NULL,
      created_at TEXT,
      updated_at TEXT
    )
  ''');
    await _ensureEcomConfigTableExists(db);

    debugPrint('[DatabaseManager] Database tables created successfully');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint(
      '[DatabaseManager] Upgrading database from version $oldVersion to $newVersion',
    );

    // Add migration logic here when schema changes
    if (oldVersion < 2) {
      // Reserved for future migrations
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN education TEXT');
      await db.execute('ALTER TABLE users ADD COLUMN spoken_language TEXT');
    }
    if (oldVersion < 4) {
      // Create avatars table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS avatars (
          id INTEGER PRIMARY KEY,
          avatar_url TEXT,
          created_at TEXT
        )
      ''');

      // Create countries table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS countries (
          id INTEGER PRIMARY KEY,
          name TEXT,
          region TEXT,
          timezone_name TEXT,
          timezone_offset TEXT,
          country_code TEXT,
          iso TEXT,
          image TEXT,
          phone_length INTEGER
        )
      ''');

      // Create profile_questions table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS profile_questions (
          question_id INTEGER PRIMARY KEY,
          question TEXT
        )
      ''');

      // Create profile_question_options table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS profile_question_options (
          option_id INTEGER PRIMARY KEY,
          question_id INTEGER,
          option_text TEXT,
          sort_order INTEGER,
          FOREIGN KEY (question_id) REFERENCES profile_questions(question_id)
        )
      ''');
    }
    if (oldVersion < 5) {
      // Add age column to users table
      try {
        await db.execute('ALTER TABLE users ADD COLUMN age TEXT');
        debugPrint('[DatabaseManager] Added age column to users table');
      } catch (e) {
        // Column might already exist, ignore error
        debugPrint('[DatabaseManager] Age column might already exist: $e');
      }
    }
    if (oldVersion < 6) {
      // Add profile data columns to users table
      try {
        await db.execute('ALTER TABLE users ADD COLUMN followers INTEGER');
        await db.execute('ALTER TABLE users ADD COLUMN following INTEGER');
        await db.execute('ALTER TABLE users ADD COLUMN user_setting TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN question_answers TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN user_specis TEXT');
        debugPrint(
          '[DatabaseManager] Added profile data columns to users table',
        );
      } catch (e) {
        // Column might already exist, ignore error
        debugPrint(
          '[DatabaseManager] Profile data columns might already exist: $e',
        );
      }
    }
    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS universities (
          id INTEGER PRIMARY KEY,
          university_name TEXT,
          status INTEGER,
          state_id INTEGER
        )
      ''');
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS tags (
          id INTEGER PRIMARY KEY,
          name TEXT
        )
      ''');
      debugPrint('[DatabaseManager] Created tags table');
    }
    if (oldVersion < 9) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN user_location TEXT');
      } catch (e) {
        debugPrint(
          '[DatabaseManager] user_location column might already exist: $e',
        );
      }
      try {
        await db.execute('ALTER TABLE users ADD COLUMN posts TEXT');
      } catch (e) {
        debugPrint('[DatabaseManager] posts column might already exist: $e');
      }
    }
    if (oldVersion < 10) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS room_types (
          id INTEGER PRIMARY KEY,
          name TEXT,
          image TEXT,
          unlock_level INTEGER,
          status INTEGER
        )
      ''');
      debugPrint('[DatabaseManager] Created room_types table');
    }
    if (oldVersion < 11) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS room_themes (
          id INTEGER PRIMARY KEY,
          name TEXT,
          image TEXT,
          unlock_level INTEGER,
          status INTEGER
        )
      ''');
      debugPrint('[DatabaseManager] Created room_themes table');
    }
    if (oldVersion < 12) {
      // Add type column to avatars table
      try {
        await db.execute('ALTER TABLE avatars ADD COLUMN type TEXT');
        debugPrint('[DatabaseManager] Added type column to avatars table');
      } catch (e) {
        // Column might already exist, ignore error
        debugPrint('[DatabaseManager] type column might already exist: $e');
      }
    }
    // Add posts & timeline_meta tables in version 13
    if (oldVersion < 13) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS posts (
          id INTEGER PRIMARY KEY,
          user_id INTEGER,
          timeline_key TEXT,
          json TEXT,
          created_at TEXT,
          updated_at TEXT,
          is_deleted INTEGER DEFAULT 0,
          is_pinned INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS timeline_meta (
          timeline_key TEXT PRIMARY KEY,
          snapshot_id TEXT,
          next_cursor TEXT,
          last_fetched_at TEXT
        )
      ''');

      debugPrint('[DatabaseManager] Created posts and timeline_meta tables');
    }
    if (oldVersion < 14) {
      // Add verify_audio_url column to users table
      try {
        await db.execute('ALTER TABLE users ADD COLUMN verify_audio_url TEXT');
        debugPrint(
          '[DatabaseManager] Added verify_audio_url column to users table',
        );
      } catch (e) {
        // Column might already exist, ignore error
        debugPrint(
          '[DatabaseManager] verify_audio_url column might already exist: $e',
        );
      }
    }

    // v51: Add is_room_join column to users (to match UserData.toJson)
    if (oldVersion < 51) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN is_room_join INTEGER');
        debugPrint(
          '[DatabaseManager] Added is_room_join column to users table',
        );
      } catch (e) {
        // Column might already exist; ignore error
        debugPrint(
          '[DatabaseManager] is_room_join column might already exist: $e',
        );
      }
    }

    if (oldVersion < 52) {
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(home_banners)");
        final hasRedirectId = tableInfo.any(
          (c) => (c['name'] as String?) == 'redirect_id',
        );
        if (!hasRedirectId) {
          await db.execute(
            'ALTER TABLE home_banners ADD COLUMN redirect_id INTEGER',
          );
          debugPrint(
            '[DatabaseManager] Added redirect_id column to home_banners table',
          );
        }
      } catch (e) {
        debugPrint(
          '[DatabaseManager] redirect_id column might already exist: $e',
        );
      }
    }

    // v53: Ensure redirect_id exists (fixes config save for DBs created at v52 with old _onCreate)
    if (oldVersion < 53) {
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(home_banners)");
        final hasRedirectId = tableInfo.any(
          (c) => (c['name'] as String?) == 'redirect_id',
        );
        if (!hasRedirectId) {
          await db.execute(
            'ALTER TABLE home_banners ADD COLUMN redirect_id INTEGER',
          );
          debugPrint(
            '[DatabaseManager] v53: Added redirect_id column to home_banners table',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] v53: redirect_id migration: $e');
      }
    }

    if (oldVersion < 15) {
      // Create live_rooms table for party live rooms
      try {
        await db.execute('''
          CREATE TABLE live_rooms (
            id INTEGER PRIMARY KEY,
            json TEXT,
            created_at TEXT,
            updated_at TEXT,
            is_deleted INTEGER DEFAULT 0
          )
        ''');
        debugPrint('[DatabaseManager] Created live_rooms table');
      } catch (e) {
        // Table might already exist, ignore error
        debugPrint(
          '[DatabaseManager] live_rooms table might already exist: $e',
        );
      }
    }

    if (oldVersion < 16) {
      // Create voice_match_users table for voice match feature
      try {
        await db.execute('''
          CREATE TABLE voice_match_users (
            id INTEGER PRIMARY KEY,
            json TEXT,
            created_at TEXT,
            updated_at TEXT,
            is_deleted INTEGER DEFAULT 0
          )
        ''');
        debugPrint('[DatabaseManager] Created voice_match_users table');
      } catch (e) {
        // Table might already exist, ignore error
        debugPrint(
          '[DatabaseManager] voice_match_users table might already exist: $e',
        );
      }
    }

    if (oldVersion < 17) {
      try {
        // Create call_connected_requirements table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS call_connected_requirements (
            id INTEGER PRIMARY KEY,
            type TEXT,
            min_quantity INTEGER,
            status INTEGER
          )
        ''');

        // Create personality_tests table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS personality_tests (
            id INTEGER PRIMARY KEY,
            title TEXT,
            image TEXT,
            description TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');
        debugPrint(
          '[DatabaseManager] Created call_connected_requirements and personality_tests tables',
        );
      } catch (e) {
        // Tables might already exist, ignore error
        debugPrint(
          '[DatabaseManager] New config tables might already exist: $e',
        );
      }
    }

    // Add family_tasks table for family config tasks
    if (oldVersion < 50) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS family_tasks (
            id INTEGER PRIMARY KEY,
            task_name TEXT,
            task_type TEXT,
            progress_required INTEGER,
            exp_reward INTEGER,
            coin_reward INTEGER,
            coin_to_exp_rule TEXT,
            extra_rule TEXT,
            task_limit TEXT,
            created_at TEXT
          )
        ''');
        debugPrint('[DatabaseManager] Created family_tasks table');
      } catch (e) {
        debugPrint(
          '[DatabaseManager] family_tasks table might already exist: $e',
        );
      }
    }

    if (oldVersion < 18) {
      try {
        // Create splash_imgs table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS splash_imgs (
            id INTEGER PRIMARY KEY,
            image TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');

        // Create voice_texts table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS voice_texts (
            id INTEGER PRIMARY KEY,
            sentence TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');

        // Create profile_backgrounds table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS profile_backgrounds (
            id INTEGER PRIMARY KEY,
            url TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');
        debugPrint(
          '[DatabaseManager] Created splash_imgs, voice_texts, and profile_backgrounds tables',
        );
      } catch (e) {
        // Tables might already exist, ignore error
        debugPrint(
          '[DatabaseManager] Remaining config tables might already exist: $e',
        );
      }
    }

    if (oldVersion < 19) {
      try {
        // Create test_results table for local caching
        await db.execute('''
      CREATE TABLE IF NOT EXISTS test_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        test_id INTEGER NOT NULL,
        result_label TEXT,
        result_data TEXT NOT NULL,
        created_at TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        image TEXT,
        UNIQUE(user_id, test_id) ON CONFLICT REPLACE
      )
    ''');

        // Create user_analytics table for storing final analytics
        await db.execute('''
      CREATE TABLE IF NOT EXISTS user_analytics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL UNIQUE,
        analytics_data TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
        debugPrint(
          '[DatabaseManager] Created test_results and user_analytics tables',
        );
      } catch (e) {
        // Table might already exist, ignore error
        debugPrint('[DatabaseManager] Migration to v19 failed: $e');
      }
    }

    if (oldVersion < 20) {
      try {
        // Create conversations table for one-on-one chats
        await db.execute('''
          CREATE TABLE IF NOT EXISTS conversations (
            id TEXT PRIMARY KEY,
            participant1_id INTEGER NOT NULL,
            participant2_id INTEGER NOT NULL,
            last_message_id TEXT,
            last_message_text TEXT,
            last_message_at TEXT,
            unread_count INTEGER DEFAULT 0,
            is_archived INTEGER DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            metadata TEXT
          )
        ''');

        // Create messages table for chat messages
        await db.execute('''
          CREATE TABLE IF NOT EXISTS messages (
            id TEXT PRIMARY KEY,
            conversation_id TEXT NOT NULL,
            sender_id INTEGER NOT NULL,
            recipient_id INTEGER NOT NULL,
            type TEXT NOT NULL DEFAULT 'text',
            content TEXT NOT NULL,
            delivery_state TEXT NOT NULL DEFAULT 'sending',
            timestamp TEXT NOT NULL,
            delivered_at TEXT,
            read_at TEXT,
            is_read INTEGER DEFAULT 0,
            reaction_count INTEGER DEFAULT 0,
            sender_avatar_url TEXT,
            sender_name TEXT,
            media_url TEXT,
            thumbnail_url TEXT,
            file_name TEXT,
            file_size INTEGER,
            mime_type TEXT,
            reply_to_message_id TEXT,
            metadata TEXT,
            retry_count INTEGER DEFAULT 0,
            error_message TEXT
          )
        ''');

        // Create indexes for efficient queries
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_messages_conversation_id ON messages(conversation_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_messages_timestamp ON messages(timestamp DESC)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_messages_sender_id ON messages(sender_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_messages_recipient_id ON messages(recipient_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_conversations_participants ON conversations(participant1_id, participant2_id)
        ''');

        // Create presence table for online/offline status
        await db.execute('''
          CREATE TABLE IF NOT EXISTS user_presence (
            user_id INTEGER PRIMARY KEY,
            status TEXT NOT NULL DEFAULT 'offline',
            last_seen_at TEXT,
            updated_at TEXT NOT NULL,
            metadata TEXT
          )
        ''');

        debugPrint(
          '[DatabaseManager] Created conversations, messages, and user_presence tables',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v20 failed: $e');
      }
    }

    if (oldVersion < 21) {
      debugPrint(
        '[DatabaseManager] Running migration to v21 (sequence_number column)',
      );
      try {
        // Check if column already exists before adding
        final result = await db.rawQuery("PRAGMA table_info(messages)");
        final hasSequenceColumn = result.any(
          (column) => column['name'] == 'sequence_number',
        );
        debugPrint(
          '[DatabaseManager] sequence_number column exists before migration: $hasSequenceColumn',
        );

        if (!hasSequenceColumn) {
          // Add sequence_number column to messages table for proper ordering
          await db.execute(
            'ALTER TABLE messages ADD COLUMN sequence_number INTEGER',
          );
          debugPrint(
            '[DatabaseManager] Successfully added sequence_number column to messages table',
          );
        } else {
          debugPrint(
            '[DatabaseManager] sequence_number column already exists, skipping ALTER TABLE',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v21 failed: $e');
        // Try to continue anyway - the app should still work with timestamp ordering
      }
    }

    if (oldVersion < 22) {
      debugPrint(
        '[DatabaseManager] Running migration to v22 (voice test questions tables)',
      );
      try {
        // Create voice_test_questions table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS voice_test_questions (
            id INTEGER PRIMARY KEY,
            question TEXT,
            status INTEGER,
            created_at TEXT
          )
        ''');

        // Create voice_test_question_options table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS voice_test_question_options (
            id INTEGER PRIMARY KEY,
            question_id INTEGER,
            option TEXT,
            status INTEGER,
            created_at TEXT,
            FOREIGN KEY (question_id) REFERENCES voice_test_questions (id)
          )
        ''');

        debugPrint('[DatabaseManager] Created voice test questions tables');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v22 failed: $e');
      }
    }

    if (oldVersion < 23) {
      debugPrint(
        '[DatabaseManager] Running migration to v23 (home banners table)',
      );
      try {
        // Create home_banners table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS home_banners (
            id INTEGER PRIMARY KEY,
            type TEXT,
            title TEXT,
            description TEXT,
            image TEXT,
            status INTEGER,
            created_at TEXT,
            updated_at TEXT
          )
        ''');

        debugPrint('[DatabaseManager] Created home banners table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v23 failed: $e');
      }
    }

    if (oldVersion < 24) {
      debugPrint(
        '[DatabaseManager] Running migration to v24 (user profile columns)',
      );
      try {
        // Add new profile columns to users table
        await db.execute('ALTER TABLE users ADD COLUMN online_status INTEGER');
        await db.execute('ALTER TABLE users ADD COLUMN is_verified INTEGER');
        await db.execute('ALTER TABLE users ADD COLUMN rashi TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN last_call_match TEXT');

        debugPrint(
          '[DatabaseManager] Added user profile columns: online_status, is_verified, rashi, last_call_match',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v24 failed: $e');
      }
    }

    if (oldVersion < 25) {
      debugPrint(
        '[DatabaseManager] Running migration to v25 (add visitors column)',
      );
      try {
        await db.execute('ALTER TABLE users ADD COLUMN visitors INTEGER');
        debugPrint('[DatabaseManager] Added visitors column to users table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v25 failed: $e');
      }
    }

    if (oldVersion < 26) {
      debugPrint(
        '[DatabaseManager] Running migration to v26 (add avatar_history table)',
      );
      try {
        // Create avatar_history table for storing user's avatar change history
        await db.execute('''
          CREATE TABLE IF NOT EXISTS avatar_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            avatar_url TEXT NOT NULL,
            avatar_type TEXT NOT NULL DEFAULT 'preset', -- 'preset', 'uploaded', 'gif'
            created_at TEXT NOT NULL,
            is_active INTEGER DEFAULT 0, -- 1 if this is the current avatar
            UNIQUE(user_id, avatar_url) ON CONFLICT REPLACE
          )
        ''');
        debugPrint('[DatabaseManager] Created avatar_history table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v26 failed: $e');
      }
    }

    if (oldVersion < 27) {
      debugPrint(
        '[DatabaseManager] Running migration to v27 (add gift tables)',
      );
      try {
        // Create gift_categories table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_categories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

        // Create gift_subcategories table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_subcategories (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES gift_categories (id) ON DELETE CASCADE
          )
        ''');

        // Create gifts table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gifts (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            subcategory_id INTEGER,
            name TEXT NOT NULL,
            icon TEXT,
            thumbnail_image TEXT NOT NULL,
            animation TEXT,
            coin_value INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES gift_categories (id) ON DELETE CASCADE,
            FOREIGN KEY (subcategory_id) REFERENCES gift_subcategories (id) ON DELETE SET NULL
          )
        ''');

        // Create indexes for better query performance
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_categories_sort_order ON gift_categories(sort_order ASC)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_subcategories_category_id ON gift_subcategories(category_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_subcategories_sort_order ON gift_subcategories(sort_order ASC)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_category_id ON gifts(category_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_subcategory_id ON gifts(subcategory_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gifts_coin_value ON gifts(coin_value ASC)
        ''');

        // Create gift_combos table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_combos (
            id INTEGER PRIMARY KEY,
            combo_name TEXT NOT NULL,
            combo_count INTEGER NOT NULL,
            description TEXT,
            is_active INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

        // Create diamond packages table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS diamond_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            diamonds INTEGER NOT NULL,
            bonus_diamonds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_diamond_packages_diamonds ON diamond_packages(diamonds ASC)
        ''');

        // Create gold packages table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gold_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            golds INTEGER NOT NULL,
            bonus_golds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gold_packages_golds ON gold_packages(golds ASC)
        ''');

        debugPrint('[DatabaseManager] Created gift tables and indexes');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v27 failed: $e');
      }
    }
    // if(oldVersion<28){
    //   try{
    //     await db.execute('''
    //       CREATE TABLE IF NOT EXISTS diamond_packages (
    //         id INTEGER PRIMARY KEY,
    //         diamonds INTEGER NOT NULL,
    //         price REAL NOT NULL,
    //         currency TEXT DEFAULT 'INR',
    //         status INTEGER DEFAULT 1,
    //         created_at TEXT
    //       )
    //     ''');
    //     await db.execute('''
    //       CREATE INDEX IF NOT EXISTS idx_diamond_packages_diamonds ON diamond_packages(diamonds ASC)
    //     ''');
    //
    //   }catch(e){debugPrint("error creating table: $e");}
    // }

    if (oldVersion < 29) {
      try {
        // Drop existing diamond_packages table if it exists
        await db.execute('DROP TABLE IF EXISTS diamond_packages');

        // Recreate with new schema
        await db.execute('''
          CREATE TABLE IF NOT EXISTS diamond_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            diamonds INTEGER NOT NULL,
            bonus_diamonds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_diamond_packages_diamonds ON diamond_packages(diamonds ASC)
        ''');
      } catch (e) {
        debugPrint("error migrating diamond_packages table: $e");
      }
    }

    if (oldVersion < 30) {
      try {
        // Create wallet table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS wallet (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL UNIQUE,
            diamonds INTEGER DEFAULT 0,
            gold INTEGER DEFAULT 0,
            last_updated TEXT DEFAULT CURRENT_TIMESTAMP
          )
        ''');
      } catch (e) {
        debugPrint("error creating wallet table: $e");
      }
    }

    if (oldVersion < 31) {
      debugPrint(
        '[DatabaseManager] Running migration to v31 (add gift_transactions table)',
      );
      try {
        // Create gift_transactions table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gift_transactions (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            gift_id INTEGER NOT NULL,
            diamonds_used INTEGER NOT NULL,
            is_availble INTEGER DEFAULT 1,
            validity INTEGER DEFAULT 1,
            created_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
            FOREIGN KEY (gift_id) REFERENCES gifts (id) ON DELETE SET NULL
          )
        ''');

        // Create indexes for better query performance
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_transactions_user_id ON gift_transactions(user_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_transactions_gift_id ON gift_transactions(gift_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gift_transactions_created_at ON gift_transactions(created_at DESC)
        ''');

        debugPrint(
          '[DatabaseManager] Created gift_transactions table and indexes',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v31 failed: $e');
      }
    }

    if (oldVersion < 32) {
      debugPrint(
        '[DatabaseManager] Running migration to v32 (add my_room column)',
      );
      try {
        // Add my_room column to users table
        await db.execute('ALTER TABLE users ADD COLUMN my_room TEXT');
        debugPrint('[DatabaseManager] Added my_room column to users table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v32 failed: $e');
      }
    }

    if (oldVersion < 33) {
      debugPrint(
        '[DatabaseManager] Running migration to v33 (add my_agency column)',
      );
      try {
        // Add my_agency column to users table
        await db.execute('ALTER TABLE users ADD COLUMN my_agency TEXT');
        debugPrint('[DatabaseManager] Added my_agency column to users table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v33 failed: $e');
      }
    }

    if (oldVersion < 34) {
      debugPrint(
        '[DatabaseManager] Running migration to v34 (add info_descriptions table)',
      );
      try {
        // Create info_descriptions table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS info_descriptions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            description_type TEXT NOT NULL,
            title TEXT,
            content TEXT NOT NULL,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP
          )
        ''');
        debugPrint('[DatabaseManager] Created info_descriptions table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v34 failed: $e');
      }
    }

    if (oldVersion < 35) {
      debugPrint('[DatabaseManager] Running migration to v35 (add VIP tables)');
      try {
        // Create vip_levels table
        await db.execute('''
      CREATE TABLE IF NOT EXISTS vip_levels (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

        // Create vip_level_identification table
        await db.execute('''
      CREATE TABLE IF NOT EXISTS vip_level_identification (
        id INTEGER PRIMARY KEY,
        level_id INTEGER NOT NULL,
        identification_name TEXT NOT NULL,
        identification_image TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT,
        FOREIGN KEY (level_id) REFERENCES vip_levels(id) ON DELETE CASCADE
      )
    ''');

        // Create vip_level_privileges table
        await db.execute('''
      CREATE TABLE IF NOT EXISTS vip_level_privileges (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

        // Create indexes for better performance
        await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_vip_level_identification_level_id ON vip_level_identification(level_id)
    ''');
        await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_vip_levels_status ON vip_levels(status)
    ''');
        await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_vip_level_privileges_status ON vip_level_privileges(status)
    ''');

        debugPrint(
          '[DatabaseManager] Created VIP tables: vip_levels, vip_level_identification, vip_level_privileges',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v35 failed: $e');
      }
    }

    if (oldVersion < 36) {
      debugPrint(
        '[DatabaseManager] Running migration to v36 (fix vip_levels table schema)',
      );
      try {
        // Check if vip_levels table exists and has old schema
        final tableInfo = await db.rawQuery("PRAGMA table_info(vip_levels)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toList();

        // If table exists with old schema, we need to recreate it
        if (tableInfo.isNotEmpty &&
            columnNames.contains('name') &&
            !columnNames.contains('level_name')) {
          debugPrint(
            '[DatabaseManager] Recreating vip_levels table with correct schema',
          );

          // Drop dependent table first to avoid foreign key constraint issues
          await db.execute('DROP TABLE IF EXISTS vip_level_identification');

          // Drop the old table
          await db.execute('DROP TABLE IF EXISTS vip_levels');

          // Create new table with correct schema
          await db.execute('''
            CREATE TABLE vip_levels (
              id INTEGER PRIMARY KEY,
              level_name TEXT NOT NULL,
              level_image TEXT,
              level_bg TEXT,
              availble_privillages TEXT,
              status INTEGER DEFAULT 1,
              validity INTEGER,
              validity_type TEXT,
              amount INTEGER,
              created_at TEXT
            )
          ''');

          // Recreate vip_level_identification table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS vip_level_identification (
              id INTEGER PRIMARY KEY,
              level_id INTEGER NOT NULL,
              identification_name TEXT NOT NULL,
              identification_image TEXT,
              status INTEGER DEFAULT 1,
              created_at TEXT,
              FOREIGN KEY (level_id) REFERENCES vip_levels(id) ON DELETE CASCADE
            )
          ''');

          // Recreate indexes
          await db.execute('''
            CREATE INDEX IF NOT EXISTS idx_vip_levels_status ON vip_levels(status)
          ''');
          await db.execute('''
            CREATE INDEX IF NOT EXISTS idx_vip_level_identification_level_id ON vip_level_identification(level_id)
          ''');

          debugPrint(
            '[DatabaseManager] Successfully recreated vip_levels table with correct schema',
          );
        } else if (tableInfo.isEmpty) {
          // Table doesn't exist, create it
          await db.execute('''
            CREATE TABLE IF NOT EXISTS vip_levels (
              id INTEGER PRIMARY KEY,
              level_name TEXT NOT NULL,
              level_image TEXT,
              level_bg TEXT,
              availble_privillages TEXT,
              status INTEGER DEFAULT 1,
              validity INTEGER,
              validity_type TEXT,
              amount INTEGER,
              created_at TEXT
            )
          ''');

          await db.execute('''
            CREATE INDEX IF NOT EXISTS idx_vip_levels_status ON vip_levels(status)
          ''');

          debugPrint(
            '[DatabaseManager] Created vip_levels table with correct schema',
          );
        } else {
          debugPrint(
            '[DatabaseManager] vip_levels table already has correct schema, skipping migration',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v36 failed: $e');
      }
    }

    if (oldVersion < 37) {
      debugPrint(
        '[DatabaseManager] Running migration to v37 (add vip_levels.validity_type)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(vip_levels)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toList();
        if (tableInfo.isNotEmpty && !columnNames.contains('validity_type')) {
          await db.execute(
            'ALTER TABLE vip_levels ADD COLUMN validity_type TEXT',
          );
          debugPrint(
            '[DatabaseManager] Added validity_type column to vip_levels',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v37 failed: $e');
      }
    }

    if (oldVersion < 38) {
      debugPrint(
        '[DatabaseManager] Running migration to v38 (add gold_packages table)',
      );
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS gold_packages (
            id INTEGER PRIMARY KEY,
            package_name TEXT NOT NULL,
            golds INTEGER NOT NULL,
            bonus_golds INTEGER DEFAULT 0,
            price REAL NOT NULL,
            currency TEXT DEFAULT 'INR',
            is_popular INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_gold_packages_golds ON gold_packages(golds ASC)
        ''');
        debugPrint('[DatabaseManager] Created gold_packages table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v38 failed: $e');
      }
    }

    if (oldVersion < 40) {
      debugPrint(
        '[DatabaseManager] Running migration to v40 (add app_key_value table)',
      );
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS app_key_value (
            key TEXT PRIMARY KEY,
            value TEXT,
            updated_at TEXT
          )
        ''');
        debugPrint(
          '[DatabaseManager] Created app_key_value table for FCM token storage',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v40 failed: $e');
      }
    }

    if (oldVersion < 39) {
      debugPrint(
        '[DatabaseManager] Running migration to v39 (add pk_config tables)',
      );
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS pk_modes (
            id INTEGER PRIMARY KEY,
            status INTEGER DEFAULT 1,
            code TEXT NOT NULL,
            label TEXT NOT NULL,
            description TEXT,
            is_active INTEGER DEFAULT 1,
            created_at TEXT,
            updated_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS pk_times_option (
            id INTEGER PRIMARY KEY,
            duration_minutes INTEGER NOT NULL,
            label TEXT NOT NULL,
            is_active INTEGER DEFAULT 1,
            created_at TEXT,
            updated_at TEXT
          )
        ''');
        debugPrint(
          '[DatabaseManager] Created pk_modes and pk_times_option tables',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v39 failed: $e');
      }
    }

    if (oldVersion < 41) {
      debugPrint(
        '[DatabaseManager] Running migration to v41 (add room gift tables)',
      );
      try {
        // Create room_gift_categories table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gift_categories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT
          )
        ''');

        // Create room_gift_subcategories table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gift_subcategories (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES room_gift_categories (id) ON DELETE CASCADE
          )
        ''');

        // Create room_gifts table
        await db.execute('''
          CREATE TABLE IF NOT EXISTS room_gifts (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            subcategory_id INTEGER,
            name TEXT NOT NULL,
            icon TEXT,
            thumbnail_image TEXT NOT NULL,
            animation TEXT,
            coin_value INTEGER DEFAULT 0,
            status INTEGER DEFAULT 1,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES room_gift_categories (id) ON DELETE CASCADE,
            FOREIGN KEY (subcategory_id) REFERENCES room_gift_subcategories (id) ON DELETE SET NULL
          )
        ''');

        // Create ecom_categories table for caching category images locally
        await db.execute('''
  CREATE TABLE IF NOT EXISTS ecom_categories (
    id INTEGER PRIMARY KEY,
    name TEXT,
    image_url TEXT,
    local_image_path TEXT,
    status INTEGER DEFAULT 1,
    created_at TEXT,
    updated_at TEXT
  )
''');

        // Create indexes for room gifts
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_categories_sort_order ON room_gift_categories(sort_order ASC)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_subcategories_category_id ON room_gift_subcategories(category_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gift_subcategories_sort_order ON room_gift_subcategories(sort_order ASC)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_category_id ON room_gifts(category_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_subcategory_id ON room_gifts(subcategory_id)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_room_gifts_coin_value ON room_gifts(coin_value ASC)
        ''');
        debugPrint('[DatabaseManager] Created room gift tables');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v41 failed: $e');
      }
    }

    if (oldVersion < 42) {
      debugPrint(
        '[DatabaseManager] Running migration to v42 (add seller_profile column)',
      );
      try {
        await db.execute('ALTER TABLE users ADD COLUMN seller_profile TEXT');
        debugPrint(
          '[DatabaseManager] Added seller_profile column to users table',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v42 failed: $e');
      }
    }

    if (oldVersion < 43) {
      debugPrint(
        '[DatabaseManager] Running migration to v43 (add vip_levels.level_bg)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(vip_levels)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toList();
        if (tableInfo.isNotEmpty && !columnNames.contains('level_bg')) {
          await db.execute('ALTER TABLE vip_levels ADD COLUMN level_bg TEXT');
          debugPrint(
            '[DatabaseManager] Added level_bg column to vip_levels table',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v43 failed: $e');
      }
    }

    if (oldVersion < 44) {
      debugPrint(
        '[DatabaseManager] Running migration to v44 (add vip_level_id & is_allow_coin_seller to users)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(users)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('vip_level_id')) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN vip_level_id INTEGER DEFAULT 0',
          );
        }
        if (!columnNames.contains('is_allow_coin_seller')) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN is_allow_coin_seller INTEGER DEFAULT 0',
          );
        }
        debugPrint(
          '[DatabaseManager] Added vip_level_id & is_allow_coin_seller columns to users table',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v44 failed: $e');
      }
    }

    if (oldVersion < 45) {
      debugPrint(
        '[DatabaseManager] Running migration to v45 (add play_store_url & child_policy to app_config)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(app_config)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('play_store_url')) {
          await db.execute(
            'ALTER TABLE app_config ADD COLUMN play_store_url TEXT',
          );
        }
        if (!columnNames.contains('child_policy')) {
          await db.execute(
            'ALTER TABLE app_config ADD COLUMN child_policy TEXT',
          );
        }
        debugPrint(
          '[DatabaseManager] Added play_store_url & child_policy columns to app_config table',
        );
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v45 failed: $e');
      }
    }

    if (oldVersion < 46) {
      debugPrint(
        '[DatabaseManager] Running migration to v46 (add all_applied_effect column)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(users)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('all_applied_effect')) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN all_applied_effect TEXT',
          );
          debugPrint(
            '[DatabaseManager] Added all_applied_effect column to users table',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v46 failed: $e');
      }
    }

    if (oldVersion < 47) {
      debugPrint(
        '[DatabaseManager] Running migration to v47 (add family_id column)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(users)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('family_id')) {
          await db.execute('ALTER TABLE users ADD COLUMN family_id INTEGER');
          debugPrint('[DatabaseManager] Added family_id column to users table');
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v47 failed: $e');
      }
    }

    if (oldVersion < 48) {
      debugPrint(
        '[DatabaseManager] Running migration to v48 (add image_public_id to home_banners)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(home_banners)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('image_public_id')) {
          await db.execute(
            'ALTER TABLE home_banners ADD COLUMN image_public_id TEXT',
          );
          debugPrint(
            '[DatabaseManager] Added image_public_id column to home_banners table',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v48 failed: $e');
      }
    }

    if (oldVersion < 49) {
      debugPrint(
        '[DatabaseManager] Running migration to v49 (add family_create_cost to app_config)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(app_config)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('family_create_cost')) {
          await db.execute(
            'ALTER TABLE app_config ADD COLUMN family_create_cost INTEGER DEFAULT 50000',
          );
          debugPrint(
            '[DatabaseManager] Added family_create_cost column to app_config table',
          );
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v49 failed: $e');
      }
    }

    if (oldVersion < 54) {
      debugPrint(
        '[DatabaseManager] Running migration to v54 (add userid to users)',
      );
      try {
        final tableInfo = await db.rawQuery("PRAGMA table_info(users)");
        final columnNames = tableInfo
            .map((row) => row['name'] as String)
            .toSet();
        if (!columnNames.contains('userid')) {
          await db.execute('ALTER TABLE users ADD COLUMN userid TEXT');
          debugPrint('[DatabaseManager] Added userid column to users table');
        }
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v54 failed: $e');
      }
    }
    //ecom
    if (oldVersion < 55) {
      debugPrint('[DatabaseManager] v55 migration running');

      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='ecom_config'",
      );

      if (result.isEmpty) {
        await _ensureEcomConfigTableExists(db);
        debugPrint('[DatabaseManager] ecom_config created (v55)');
      }
    }
    if (oldVersion < 56) {
      debugPrint('[DatabaseManager] v56: ensuring ecom_config table');
      await _ensureEcomConfigTableExists(db);
    }

    if (oldVersion < 57) {
      debugPrint(
        '[DatabaseManager] Running migration to v57 (add level column to users)',
      );
      try {
        final tableInfo = await db.rawQuery('PRAGMA table_info(users)');
        final columnNames =
            tableInfo.map((row) => row['name'] as String).toSet();
        if (!columnNames.contains('level')) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN level INTEGER DEFAULT 1',
          );
        }
        debugPrint('[DatabaseManager] Added level column to users table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v57 failed: $e');
      }
    }

    if (oldVersion < 58) {
      debugPrint(
        '[DatabaseManager] Running migration to v58 (add superbeans column to users)',
      );
      try {
        final tableInfo = await db.rawQuery('PRAGMA table_info(users)');
        final columnNames =
            tableInfo.map((row) => row['name'] as String).toSet();
        if (!columnNames.contains('superbeans')) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN superbeans INTEGER DEFAULT 0',
          );
        }
        debugPrint('[DatabaseManager] Added superbeans column to users table');
      } catch (e) {
        debugPrint('[DatabaseManager] Migration to v58 failed: $e');
      }
    }

    debugPrint('[DatabaseManager] Database upgrade completed');
  }

  static Future<void> _ensureEcomConfigTableExists(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS ecom_config (
  id INTEGER PRIMARY KEY,
  key TEXT,
  value TEXT,
  updated_at TEXT
)
''');
  }

  /// Pehle [saveConfig]/[clearConfig] se call karein — purane app install jahan
  /// migration se table miss ho gaya ho (DELETE error avoid).
  Future<void> ensureEcomConfigTable() async {
    final db = await database;
    await _ensureEcomConfigTableExists(db);
  }

  /// Close the database connection
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      debugPrint('[DatabaseManager] Database closed');
    }
  }

  /// Reset database - deletes and recreates all tables
  /// USE WITH CAUTION: This will delete all local data
  Future<void> resetDatabase() async {
    debugPrint('[DatabaseManager] Resetting database...');

    // Close current connection
    await close();

    // Delete database file
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    await deleteDatabase(path);

    debugPrint(
      '[DatabaseManager] Database file deleted, will recreate on next access',
    );

    // Force recreation by clearing the cached instance
    _database = null;
  }

  /// Ensure specific table exists (migration safety check)
  Future<void> ensureTableExists(String tableName, String createSql) async {
    final db = await database;
    try {
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'",
      );

      if (tables.isEmpty) {
        await db.execute(createSql);
        debugPrint('[DatabaseManager] Created missing table: $tableName');
      }
    } catch (e) {
      debugPrint(
        '[DatabaseManager] Error ensuring table $tableName exists: $e',
      );
    }
  }

  /// Force run migration to v21 (for debugging)
  Future<void> forceMigrationToV21() async {
    final db = await database;
    final currentVersion = await db.getVersion();
    debugPrint('[DatabaseManager] Current database version: $currentVersion');

    if (currentVersion < 21) {
      debugPrint('[DatabaseManager] Forcing migration to v21...');
      await _onUpgrade(db, currentVersion, 21);
      await db.setVersion(21);
      debugPrint('[DatabaseManager] Migration completed, version set to 21');
    } else {
      debugPrint('[DatabaseManager] Already at version 21 or higher');
    }
  }

  /// Clear all data (for testing/logout)
  /// This clears ALL user-specific data to prevent data leakage between users
  Future<void> clearAllData() async {
    debugPrint('[DatabaseManager] Clearing all user data...');
    final db = await database;

    try {
      await db.transaction((txn) async {
        // User authentication data
        await txn.delete('users');

        // Chat data - CRITICAL FOR PRIVACY
        await txn.delete('conversations');
        await txn.delete('messages');
        await txn.delete('user_presence');

        // User-generated content
        await txn.delete('posts');
        await txn.delete('timeline_meta');

        // User test results and analytics
        await txn.delete('test_results');

        // user_analytics table might not exist in all versions
        try {
          await txn.delete('user_analytics');
        } catch (e) {
          debugPrint(
            '[DatabaseManager] user_analytics table not found, skipping: $e',
          );
        }

        // Avatar history
        await txn.delete('avatar_history');

        // Live rooms and voice match
        await txn.delete('live_rooms');
        // Note: voice_match_users table might not exist in all versions
        try {
          await txn.delete('voice_match_users');
        } catch (e) {
          // Silently ignore if table doesn't exist
        }

        try {
          await txn.delete('wallet');
        } catch (e) {
          debugPrint('[DatabaseManager] wallet table not found, skipping: $e');
        }
        try {
          await txn.delete('gift_transactions');
        } catch (e) {
          debugPrint(
            '[DatabaseManager] gift_transactions table not found, skipping: $e',
          );
        }
      });

      debugPrint('[DatabaseManager] ✅ All user data cleared successfully');
    } catch (e) {
      debugPrint('[DatabaseManager] ❌ Error clearing data: $e');
      rethrow;
    }
  }

  /// Clear only configuration data (for cache refresh)
  /// Use this when you want to refresh app config without logging out the user
  Future<void> clearConfigData() async {
    debugPrint('[DatabaseManager] Clearing configuration data...');
    final db = await database;

    try {
      await db.transaction((txn) async {
        await txn.delete('app_config');
        await txn.delete('interests');
        await txn.delete('occupations');
        await txn.delete('education');
        await txn.delete('languages');
        await txn.delete('avatars');
        await txn.delete('countries');
        await txn.delete('profile_question_options');
        await txn.delete('profile_questions');
        await txn.delete('universities');
        await txn.delete('tags');
        await txn.delete('room_types');
        await txn.delete('room_themes');
        await txn.delete('call_connected_requirements');
        await txn.delete('personality_tests');
        await txn.delete('splash_imgs');
        await txn.delete('voice_texts');
        await txn.delete('profile_backgrounds');
        await txn.delete('info_descriptions');
      });

      debugPrint('[DatabaseManager] ✅ Configuration data cleared successfully');
    } catch (e) {
      debugPrint('[DatabaseManager] ❌ Error clearing config data: $e');
      rethrow;
    }
  }
}

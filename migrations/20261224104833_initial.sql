-- Kirak Migration: 20261224104833_initial
-- Generated: 2026-12-24T10:48:33Z
-- + NEW TABLE: comments
-- + NEW TABLE: posts
-- + NEW TABLE: kirak_rate_limits
-- + NEW TABLE: users
-- + NEW TABLE: auth_tokens
-- + NEW TABLE: auth_social
-- + NEW TABLE: auth_mfa
-- + NEW TABLE: auth_mfa_backup_codes
-- + NEW TABLE: auth_codes
-- + NEW TABLE: auth_oauth_clients
-- + NEW TABLE: auth_oauth_grants
-- + NEW TABLE: auth_token_blacklist

-- BEGIN:MYSQL
CREATE TABLE IF NOT EXISTS `comments` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `body` VARCHAR(255) NOT NULL,
    `rating` INT,
    `user_id` CHAR(36) NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_comments_user_id` ON `comments` (`user_id`);

CREATE TABLE IF NOT EXISTS `posts` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `title` VARCHAR(255) NOT NULL,
    `content` TEXT,
    `user_id` CHAR(36) NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_posts_user_id` ON `posts` (`user_id`);

CREATE TABLE IF NOT EXISTS `kirak_rate_limits` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `key` VARCHAR(255) NOT NULL,
    `count` INT NOT NULL DEFAULT 1,
    `window_start` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `users` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `email` VARCHAR(255),
    `password` VARCHAR(255),
    `first_name` VARCHAR(255),
    `last_name` VARCHAR(255),
    `phone_number` VARCHAR(255),
    `role` VARCHAR(50) NOT NULL DEFAULT 'user',
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `is_verified` TINYINT(1) NOT NULL DEFAULT 0,
    `last_login_at` DATETIME,
    `device_token` VARCHAR(255),
    `closed_at` DATETIME,
    `purge_at` DATETIME,
    `closed_by` VARCHAR(64),
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME,
    UNIQUE (`email`),
    UNIQUE (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_users_purge_at` ON `users` (`purge_at`);

CREATE TABLE IF NOT EXISTS `auth_tokens` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `token_hash` VARCHAR(255) NOT NULL,
    `token_type` VARCHAR(255) NOT NULL DEFAULT 'refresh',
    `ip_address` VARCHAR(255),
    `user_agent` VARCHAR(255),
    `expires_at` DATETIME,
    `name` VARCHAR(255),
    `key_prefix` VARCHAR(255),
    `last_used_at` DATETIME,
    `family_id` VARCHAR(255),
    `rotated_at` DATETIME,
    `scopes` TEXT,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`token_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_tokens_user_id` ON `auth_tokens` (`user_id`);
CREATE INDEX `idx_auth_tokens_family_id` ON `auth_tokens` (`family_id`);

CREATE TABLE IF NOT EXISTS `auth_social` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `provider` VARCHAR(255) NOT NULL,
    `uid` VARCHAR(255) NOT NULL,
    `user_id` CHAR(36) NOT NULL,
    `extra_data` TEXT,
    `key_id` VARCHAR(8),
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_social_user_id` ON `auth_social` (`user_id`);
CREATE UNIQUE INDEX `uq_auth_social_provider_uid` ON `auth_social` (`provider`, `uid`);

CREATE TABLE IF NOT EXISTS `auth_mfa` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `name` VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    `totp_secret` TEXT,
    `key_id` VARCHAR(8),
    `confirmed_at` DATETIME,
    `last_used_step` INT NOT NULL DEFAULT 0,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_mfa_user_id` ON `auth_mfa` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_mfa_backup_codes` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `user_id` CHAR(36) NOT NULL,
    `codes` TEXT NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `auth_codes` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `channel` VARCHAR(16) NOT NULL,
    `destination` VARCHAR(255) NOT NULL,
    `purpose` VARCHAR(64) NOT NULL,
    `user_id` CHAR(36),
    `otp_hash` VARCHAR(255) NOT NULL,
    `attempts` INT NOT NULL DEFAULT 0,
    `expires_at` DATETIME NOT NULL,
    `used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_codes_destination_purpose` ON `auth_codes` (`destination`, `purpose`);
CREATE INDEX `idx_auth_codes_user_id` ON `auth_codes` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_oauth_clients` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `uri` VARCHAR(500),
    `redirect_uris` TEXT NOT NULL,
    `registered_by` VARCHAR(255) NOT NULL,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_oauth_clients_registered_by_last_used_at` ON `auth_oauth_clients` (`registered_by`, `last_used_at`);

CREATE TABLE IF NOT EXISTS `auth_oauth_grants` (
    `id` CHAR(36) NOT NULL PRIMARY KEY,
    `family_id` VARCHAR(36) NOT NULL,
    `user_id` CHAR(36) NOT NULL,
    `client_id` VARCHAR(500) NOT NULL,
    `client_name` VARCHAR(100) NOT NULL,
    `client_uri` VARCHAR(500),
    `server` VARCHAR(255) NOT NULL,
    `scope` VARCHAR(255) NOT NULL,
    `last_used_at` DATETIME,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`family_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE INDEX `idx_auth_oauth_grants_user_id` ON `auth_oauth_grants` (`user_id`);

CREATE TABLE IF NOT EXISTS `auth_token_blacklist` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `jti` VARCHAR(255) NOT NULL,
    `expires_at` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (`jti`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
-- END:MYSQL

-- BEGIN:POSTGRESQL
CREATE TABLE IF NOT EXISTS "comments" (
    "id" UUID NOT NULL PRIMARY KEY,
    "body" VARCHAR(255) NOT NULL,
    "rating" INTEGER,
    "user_id" UUID NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_comments_user_id" ON "comments" ("user_id");

CREATE TABLE IF NOT EXISTS "posts" (
    "id" UUID NOT NULL PRIMARY KEY,
    "title" VARCHAR(255) NOT NULL,
    "content" TEXT,
    "user_id" UUID NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_posts_user_id" ON "posts" ("user_id");

CREATE TABLE IF NOT EXISTS "kirak_rate_limits" (
    "id" BIGSERIAL PRIMARY KEY,
    "key" VARCHAR(255) NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 1,
    "window_start" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("key")
);

CREATE TABLE IF NOT EXISTS "users" (
    "id" UUID NOT NULL PRIMARY KEY,
    "email" VARCHAR(255),
    "password" VARCHAR(255),
    "first_name" VARCHAR(255),
    "last_name" VARCHAR(255),
    "phone_number" VARCHAR(255),
    "role" VARCHAR(50) NOT NULL DEFAULT 'user',
    "is_active" BOOLEAN NOT NULL DEFAULT TRUE,
    "is_verified" BOOLEAN NOT NULL DEFAULT FALSE,
    "last_login_at" TIMESTAMP,
    "device_token" VARCHAR(255),
    "closed_at" TIMESTAMP,
    "purge_at" TIMESTAMP,
    "closed_by" VARCHAR(64),
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "deleted_at" TIMESTAMP,
    UNIQUE ("email"),
    UNIQUE ("phone_number")
);
CREATE INDEX "idx_users_purge_at" ON "users" ("purge_at");

CREATE TABLE IF NOT EXISTS "auth_tokens" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "token_type" VARCHAR(255) NOT NULL DEFAULT 'refresh',
    "ip_address" VARCHAR(255),
    "user_agent" VARCHAR(255),
    "expires_at" TIMESTAMP,
    "name" VARCHAR(255),
    "key_prefix" VARCHAR(255),
    "last_used_at" TIMESTAMP,
    "family_id" VARCHAR(255),
    "rotated_at" TIMESTAMP,
    "scopes" JSONB,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("token_hash")
);
CREATE INDEX "idx_auth_tokens_user_id" ON "auth_tokens" ("user_id");
CREATE INDEX "idx_auth_tokens_family_id" ON "auth_tokens" ("family_id");

CREATE TABLE IF NOT EXISTS "auth_social" (
    "id" UUID NOT NULL PRIMARY KEY,
    "provider" VARCHAR(255) NOT NULL,
    "uid" VARCHAR(255) NOT NULL,
    "user_id" UUID NOT NULL,
    "extra_data" TEXT,
    "key_id" VARCHAR(8),
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_social_user_id" ON "auth_social" ("user_id");
CREATE UNIQUE INDEX "uq_auth_social_provider_uid" ON "auth_social" ("provider", "uid");

CREATE TABLE IF NOT EXISTS "auth_mfa" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "name" VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    "totp_secret" TEXT,
    "key_id" VARCHAR(8),
    "confirmed_at" TIMESTAMP,
    "last_used_step" INTEGER NOT NULL DEFAULT 0,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_mfa_user_id" ON "auth_mfa" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_mfa_backup_codes" (
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id" UUID NOT NULL,
    "codes" TEXT NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("user_id")
);

CREATE TABLE IF NOT EXISTS "auth_codes" (
    "id" UUID NOT NULL PRIMARY KEY,
    "channel" VARCHAR(16) NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "purpose" VARCHAR(64) NOT NULL,
    "user_id" UUID,
    "otp_hash" VARCHAR(255) NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMP NOT NULL,
    "used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_codes_destination_purpose" ON "auth_codes" ("destination", "purpose");
CREATE INDEX "idx_auth_codes_user_id" ON "auth_codes" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_oauth_clients" (
    "id" UUID NOT NULL PRIMARY KEY,
    "name" VARCHAR(100) NOT NULL,
    "uri" VARCHAR(500),
    "redirect_uris" JSONB NOT NULL,
    "registered_by" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX "idx_auth_oauth_clients_registered_by_last_used_at" ON "auth_oauth_clients" ("registered_by", "last_used_at");

CREATE TABLE IF NOT EXISTS "auth_oauth_grants" (
    "id" UUID NOT NULL PRIMARY KEY,
    "family_id" VARCHAR(36) NOT NULL,
    "user_id" UUID NOT NULL,
    "client_id" VARCHAR(500) NOT NULL,
    "client_name" VARCHAR(100) NOT NULL,
    "client_uri" VARCHAR(500),
    "server" VARCHAR(255) NOT NULL,
    "scope" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("family_id")
);
CREATE INDEX "idx_auth_oauth_grants_user_id" ON "auth_oauth_grants" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_token_blacklist" (
    "id" BIGSERIAL PRIMARY KEY,
    "jti" VARCHAR(255) NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE ("jti")
);
-- END:POSTGRESQL

-- BEGIN:SQLITE
CREATE TABLE IF NOT EXISTS "comments" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "body" VARCHAR(255) NOT NULL,
    "rating" INTEGER,
    "user_id" CHAR(36) NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_comments_user_id" ON "comments" ("user_id");

CREATE TABLE IF NOT EXISTS "posts" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "title" VARCHAR(255) NOT NULL,
    "content" TEXT,
    "user_id" CHAR(36) NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP
);
CREATE INDEX "idx_posts_user_id" ON "posts" ("user_id");

CREATE TABLE IF NOT EXISTS "kirak_rate_limits" (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "key" VARCHAR(255) NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 1,
    "window_start" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("key")
);

CREATE TABLE IF NOT EXISTS "users" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "email" VARCHAR(255),
    "password" VARCHAR(255),
    "first_name" VARCHAR(255),
    "last_name" VARCHAR(255),
    "phone_number" VARCHAR(255),
    "role" VARCHAR(50) NOT NULL DEFAULT 'user',
    "is_active" BOOLEAN NOT NULL DEFAULT 1,
    "is_verified" BOOLEAN NOT NULL DEFAULT 0,
    "last_login_at" TIMESTAMP,
    "device_token" VARCHAR(255),
    "closed_at" TIMESTAMP,
    "purge_at" TIMESTAMP,
    "closed_by" VARCHAR(64),
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP,
    UNIQUE ("email"),
    UNIQUE ("phone_number")
);
CREATE INDEX "idx_users_purge_at" ON "users" ("purge_at");

CREATE TABLE IF NOT EXISTS "auth_tokens" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "token_type" VARCHAR(255) NOT NULL DEFAULT 'refresh',
    "ip_address" VARCHAR(255),
    "user_agent" VARCHAR(255),
    "expires_at" TIMESTAMP,
    "name" VARCHAR(255),
    "key_prefix" VARCHAR(255),
    "last_used_at" TIMESTAMP,
    "family_id" VARCHAR(255),
    "rotated_at" TIMESTAMP,
    "scopes" TEXT,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("token_hash")
);
CREATE INDEX "idx_auth_tokens_user_id" ON "auth_tokens" ("user_id");
CREATE INDEX "idx_auth_tokens_family_id" ON "auth_tokens" ("family_id");

CREATE TABLE IF NOT EXISTS "auth_social" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "provider" VARCHAR(255) NOT NULL,
    "uid" VARCHAR(255) NOT NULL,
    "user_id" CHAR(36) NOT NULL,
    "extra_data" TEXT,
    "key_id" VARCHAR(8),
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_social_user_id" ON "auth_social" ("user_id");
CREATE UNIQUE INDEX "uq_auth_social_provider_uid" ON "auth_social" ("provider", "uid");

CREATE TABLE IF NOT EXISTS "auth_mfa" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "name" VARCHAR(64) NOT NULL DEFAULT 'Authenticator',
    "totp_secret" TEXT,
    "key_id" VARCHAR(8),
    "confirmed_at" TIMESTAMP,
    "last_used_step" INTEGER NOT NULL DEFAULT 0,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_mfa_user_id" ON "auth_mfa" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_mfa_backup_codes" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "user_id" CHAR(36) NOT NULL,
    "codes" TEXT NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("user_id")
);

CREATE TABLE IF NOT EXISTS "auth_codes" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "channel" VARCHAR(16) NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "purpose" VARCHAR(64) NOT NULL,
    "user_id" CHAR(36),
    "otp_hash" VARCHAR(255) NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMP NOT NULL,
    "used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_codes_destination_purpose" ON "auth_codes" ("destination", "purpose");
CREATE INDEX "idx_auth_codes_user_id" ON "auth_codes" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_oauth_clients" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "name" VARCHAR(100) NOT NULL,
    "uri" VARCHAR(500),
    "redirect_uris" TEXT NOT NULL,
    "registered_by" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "idx_auth_oauth_clients_registered_by_last_used_at" ON "auth_oauth_clients" ("registered_by", "last_used_at");

CREATE TABLE IF NOT EXISTS "auth_oauth_grants" (
    "id" CHAR(36) NOT NULL PRIMARY KEY,
    "family_id" VARCHAR(36) NOT NULL,
    "user_id" CHAR(36) NOT NULL,
    "client_id" VARCHAR(500) NOT NULL,
    "client_name" VARCHAR(100) NOT NULL,
    "client_uri" VARCHAR(500),
    "server" VARCHAR(255) NOT NULL,
    "scope" VARCHAR(255) NOT NULL,
    "last_used_at" TIMESTAMP,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("family_id")
);
CREATE INDEX "idx_auth_oauth_grants_user_id" ON "auth_oauth_grants" ("user_id");

CREATE TABLE IF NOT EXISTS "auth_token_blacklist" (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "jti" VARCHAR(255) NOT NULL,
    "expires_at" TIMESTAMP NOT NULL,
    "created_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE ("jti")
);
-- END:SQLITE

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- create 1st table (normally called accounts)
CREATE TABLE :TABLE1 (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(), 
  username TEXT UNIQUE NOT NULL, 
  password TEXT NOT NULL, 
  is_admin BOOLEAN DEFAULT false, 
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- create 2nd table (normally called media)
CREATE TABLE :TABLE2 (
  id VARCHAR(100) PRIMARY KEY,
  post_date TIMESTAMPTZ NOT NULL,
  post_tags JSONB,
  tags_vector tsvector,
  post_notes INTEGER,
  post_title TEXT,
  post_url TEXT,
  post_id BIGINT,
  fetched_at TIMESTAMPTZ,
  inserted_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_tags_vector() RETURNS TRIGGER AS $$
BEGIN
NEW.tags_vector := to_tsvector(
    'english',
    COALESCE(
    (
        SELECT string_agg(value, ' ')
        FROM jsonb_array_elements_text(NEW.post_tags) AS value
    ),
    ''
    )
);
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_tags_vector_media
BEFORE INSERT OR UPDATE ON media
FOR EACH ROW
EXECUTE FUNCTION update_tags_vector();


-- create 3rd table (normally called media_versions);
CREATE TABLE :TABLE3 (
  id SERIAL PRIMARY KEY,
  media_id VARCHAR(100) REFERENCES media(id) ON DELETE CASCADE,
  resolution TEXT CHECK (resolution IN ('lowres', 'highres')),
  media_url TEXT UNIQUE,
  media_type TEXT
);

-- create 4th table (normally called metadata)
CREATE TABLE :TABLE4 (
  id SERIAL PRIMARY KEY,
  description TEXT,
  last_fetched TIMESTAMPTZ
);

-- forces one row only in metadata
CREATE UNIQUE INDEX single_row ON metadata ((true));

INSERT INTO :TABLE4 (description, last_fetched) VALUES ('initial', now());


-- create 5th table (normally called site_settings)
CREATE TABLE :TABLE5 (
  id SERIAL PRIMARY KEY,
  key VARCHAR(100) NOT NULL UNIQUE,
  value TEXT,
  type VARCHAR(20),
  key_name TEXT,
  updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT  CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER set_updated_at
BEFORE UPDATE ON site_settings
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- create 6th table (normally called local_media)
CREATE TABLE :TABLE6 (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  file_name TEXT UNIQUE NOT NULL,
  post_title TEXT NOT NULL,
  post_tags JSONB NOT NULL,
  tags_vector tsvector,
  formatted_date TEXT,
  post_description TEXT,
  post_url TEXT,
  inserted_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TRIGGER trigger_update_tags_vector_local_media
BEFORE INSERT OR UPDATE ON local_media
FOR EACH ROW
EXECUTE FUNCTION update_tags_vector();

-- create 7th table (normally called chat_messages)
CREATE TABLE :TABLE7 (
  id BIGSERIAL PRIMARY KEY,
  message_id UUID NOT NULL UNIQUE,
  text TEXT NOT NULL,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  user_id VARCHAR(100),
  metadata JSONB
);

-- create 8th table (normally called local_media_likes)
CREATE TABLE :TABLE8 (
  id SERIAL PRIMARY KEY,
  media_file_name TEXT NOT NULL REFERENCES local_media(file_name) ON DELETE CASCADE,
  ip_address INET NOT NULL,
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE (media_file_name, ip_address)
);
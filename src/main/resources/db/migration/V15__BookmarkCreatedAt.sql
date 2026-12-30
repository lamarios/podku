-- lets bookmarks be listed oldest first, newest last. Existing bookmarks get the migration time
ALTER TABLE episode_bookmarks
    ADD COLUMN created_at timestamptz NOT NULL DEFAULT now();

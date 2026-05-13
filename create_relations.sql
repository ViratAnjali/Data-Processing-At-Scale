ALTER TABLE authors
ADD CONSTRAINT author_name UNIQUE (name);

ALTER TABLE subreddits
ADD CONSTRAINT subreddit_display_name UNIQUE (display_name),
ADD CONSTRAINT subreddit_name UNIQUE (name);

ALTER TABLE submissions
ADD CONSTRAINT fk_submissions_authors
FOREIGN KEY (author)
REFERENCES authors (name)
ON DELETE CASCADE;

ALTER TABLE submissions
ADD CONSTRAINT fk_submissions_subreddits
FOREIGN KEY (subreddit_id)
REFERENCES subreddits (name)
ON DELETE CASCADE;

ALTER TABLE comments
ADD CONSTRAINT fk_comments_authors
FOREIGN KEY (author)
REFERENCES authors (name)
ON DELETE CASCADE;

ALTER TABLE comments
ADD CONSTRAINT fk_comments_subreddit_1
FOREIGN KEY (subreddit)
REFERENCES subreddits (display_name)
ON DELETE CASCADE;

ALTER TABLE comments
ADD CONSTRAINT fk_comments_subreddit_2
FOREIGN KEY (subreddit_id)
REFERENCES subreddits (name)
ON DELETE CASCADE;



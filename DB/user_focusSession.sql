CREATE TABLE users(
	user_id INT AUTO_INCREMENT PRIMARY KEY,
    total_minutes DECIMAL(14, 4) NOT NULL DEFAULT 0,
    experience BIGINT NOT NULL DEFAULT 0,
    money DECIMAL(12, 2) NOT NULL DEFAULT 0
);

CREATE TABLE focus_sessions(
	id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    duration_seconds INT NOT NULL,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    INDEX idx_user_sessions (user_id, id)
)
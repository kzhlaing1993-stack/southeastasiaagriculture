-- notifications_ddl.sql
-- Table matching the provided screenshot: id, title, text, created_at

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `text` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Example rows
INSERT INTO `notifications` (`title`, `text`) VALUES
('Welcome', 'Thanks for installing the app'),
('New Article', 'Check out our latest article on rice farming'),
('Maintenance', 'Scheduled maintenance at 03:00 UTC');

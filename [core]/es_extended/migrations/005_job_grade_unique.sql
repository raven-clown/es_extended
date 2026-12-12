ALTER TABLE `job_grades` ADD UNIQUE INDEX IF NOT EXISTS `job_grade` (`job_name`, `grade`);

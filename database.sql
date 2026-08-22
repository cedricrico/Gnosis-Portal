-- ============================================================
-- Gnosis Portal - Database Schema & Seed Data
-- Database Name: gnosis_portal
-- Compatible with XAMPP (MySQL / MariaDB)
-- ============================================================

CREATE DATABASE IF NOT EXISTS `gnosis_portal` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `gnosis_portal`;

-- ------------------------------------------------------------
-- Drop tables in order of foreign key dependency
-- ------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `billing`;
DROP TABLE IF EXISTS `tickets`;
DROP TABLE IF EXISTS `schedules`;
DROP TABLE IF EXISTS `subjects`;
DROP TABLE IF EXISTS `faculty`;
DROP TABLE IF EXISTS `rooms`;
DROP TABLE IF EXISTS `sections`;
DROP TABLE IF EXISTS `courses`;
DROP TABLE IF EXISTS `policies`;
DROP TABLE IF EXISTS `applications`;
DROP TABLE IF EXISTS `students`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. Users Table (Authentication and Role Governance)
-- ------------------------------------------------------------
CREATE TABLE `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `email` VARCHAR(150) UNIQUE NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL COMMENT 'Bcrypt hash of: password123',
  `role` ENUM('student', 'admin', 'records', 'finance', 'admission') NOT NULL,
  `status` ENUM('active', 'inactive') DEFAULT 'active',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 2. Students Table (Profiles and Enrollment Progress)
-- ------------------------------------------------------------
CREATE TABLE `students` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT UNIQUE NULL,
  `student_id` VARCHAR(20) UNIQUE NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `program` VARCHAR(100) NOT NULL,
  `year_level` VARCHAR(20) NOT NULL,
  `section` VARCHAR(50) NULL,
  `shift` VARCHAR(50) DEFAULT 'Morning Shift',
  `enrollment_status` ENUM('Registration Open', 'Pending Payment', 'Enrolled', 'Conditional', 'Dropped') DEFAULT 'Registration Open',
  `enrolled_units` INT DEFAULT 0,
  `clearance` ENUM('Cleared', 'Pending', 'Finance Hold') DEFAULT 'Cleared',
  `guardian_name` VARCHAR(150) NULL,
  `guardian_contact` VARCHAR(50) NULL,
  `emergency_name` VARCHAR(150) NULL,
  `emergency_contact` VARCHAR(50) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 3. Applications Table (Admission & Waiver Appeals)
-- ------------------------------------------------------------
CREATE TABLE `applications` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `application_no` VARCHAR(20) UNIQUE NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `program` VARCHAR(100) NOT NULL,
  `date_applied` VARCHAR(30) NOT NULL,
  `gwa` DECIMAL(5, 2) NOT NULL,
  `stage` VARCHAR(100) NOT NULL,
  `status` ENUM('pending', 'approved', 'rejected', 'incomplete', 'appeal') DEFAULT 'pending',
  `waiver_type` VARCHAR(100) NULL,
  `waiver_details` TEXT NULL,
  `remarks` TEXT NULL,
  `file_path` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 4. Policies Table (Admission System Criteria/Settings)
-- ------------------------------------------------------------
CREATE TABLE `policies` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `policy_key` VARCHAR(100) UNIQUE NOT NULL,
  `policy_value` VARCHAR(255) NOT NULL,
  `description` TEXT NULL,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 5. Courses Table (Curriculum & Enrollment Quotas)
-- ------------------------------------------------------------
CREATE TABLE `faculty` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `faculty_id` VARCHAR(20) UNIQUE NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `credentials` VARCHAR(150) NOT NULL DEFAULT '',
  `department` VARCHAR(150) NOT NULL,
  `employment_status` ENUM('fulltime', 'parttime') NOT NULL DEFAULT 'fulltime',
  `assigned_subjects` VARCHAR(500) NOT NULL DEFAULT '',
  `teaching_units` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `email` VARCHAR(150) UNIQUE NOT NULL,
  `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY `idx_faculty_department` (`department`),
  KEY `idx_faculty_employment` (`employment_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `subjects` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `subject_code` VARCHAR(20) NOT NULL,
  `subject_name` VARCHAR(150) NOT NULL,
  `program_code` VARCHAR(20) NOT NULL,
  `year_level` TINYINT UNSIGNED NOT NULL,
  `semester` TINYINT UNSIGNED NOT NULL,
  `units` TINYINT UNSIGNED NOT NULL DEFAULT 3,
  `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_subject_program_code` (`subject_code`, `program_code`),
  KEY `idx_subject_curriculum` (`program_code`, `year_level`, `semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `courses` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `course_code` VARCHAR(20) UNIQUE NOT NULL,
  `course_name` VARCHAR(150) NOT NULL,
  `units` INT NOT NULL,
  `department` VARCHAR(100) NOT NULL,
  `max_capacity` INT NOT NULL,
  `current_enrollment` INT DEFAULT 0,
  `status` ENUM('open', 'closed', 'expanded') DEFAULT 'open'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sections Table (Academic Section Lifecycle)
-- ------------------------------------------------------------
CREATE TABLE `sections` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `section_code` VARCHAR(30) NOT NULL,
  `program_code` VARCHAR(20) NOT NULL,
  `year_level` TINYINT UNSIGNED NOT NULL,
  `semester` TINYINT UNSIGNED NOT NULL,
  `academic_year` VARCHAR(20) NOT NULL,
  `max_students` INT UNSIGNED NOT NULL DEFAULT 40,
  `status` ENUM('Draft', 'Published') NOT NULL DEFAULT 'Draft',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_section_term` (`section_code`, `academic_year`, `semester`),
  KEY `idx_section_term` (`academic_year`, `semester`, `program_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Rooms Table (Scheduling Resource Availability)
-- ------------------------------------------------------------
CREATE TABLE `rooms` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `room_code` VARCHAR(30) UNIQUE NOT NULL,
  `room_name` VARCHAR(100) NOT NULL,
  `room_type` ENUM('LEC', 'LAB') NOT NULL DEFAULT 'LEC',
  `capacity` INT UNSIGNED NOT NULL DEFAULT 40,
  `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `rooms` (`room_code`, `room_name`, `room_type`, `capacity`) VALUES
('Room 101', 'Room 101', 'LEC', 40),
('Room 201', 'Room 201', 'LEC', 40),
('Room 202', 'Room 202', 'LEC', 40),
('Room 203', 'Room 203', 'LEC', 40),
('Room 204', 'Room 204', 'LEC', 40),
('Room 205', 'Room 205', 'LEC', 40),
('Room 305', 'Room 305', 'LEC', 50),
('CLAB-1', 'Computer Lab 1', 'LAB', 40),
('CLAB-2', 'Computer Lab 2', 'LAB', 40),
('CLAB-3', 'Computer Lab 3', 'LAB', 35),
('NLAB-1', 'Nursing Skills Lab', 'LAB', 30),
('NLAB-2', 'Nursing Simulation Lab', 'LAB', 40);

-- ------------------------------------------------------------
-- 6. Schedules Table (Class Scheduling & Allocations)
-- ------------------------------------------------------------
CREATE TABLE `schedules` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `section_id` INT NULL,
  `course_id` INT NOT NULL,
  `subject_id` INT NULL,
  `subject_code` VARCHAR(20) NULL,
  `subject_title` VARCHAR(150) NULL,
  `units` TINYINT UNSIGNED NOT NULL DEFAULT 3,
  `schedule_type` ENUM('LEC', 'LAB') NOT NULL DEFAULT 'LEC',
  `section` VARCHAR(20) NOT NULL,
  `faculty` VARCHAR(150) NOT NULL,
  `room` VARCHAR(50) NOT NULL,
  `day` VARCHAR(30) NOT NULL,
  `time_slot` VARCHAR(50) NOT NULL,
  CONSTRAINT `fk_schedules_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_schedules_section` FOREIGN KEY (`section_id`) REFERENCES `sections` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 7. Tickets Table (Helpdesk Tickets & Inquiries)
-- ------------------------------------------------------------
CREATE TABLE `tickets` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `ticket_no` VARCHAR(20) UNIQUE NOT NULL,
  `submitter_name` VARCHAR(150) NOT NULL,
  `submitter_role` VARCHAR(50) DEFAULT 'Student',
  `category` VARCHAR(100) NOT NULL,
  `priority` ENUM('Low', 'Medium', 'High') DEFAULT 'Medium',
  `details` TEXT NOT NULL,
  `status` ENUM('open', 'resolved', 'closed') DEFAULT 'open',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 8. Billing Table (Fees & Tuition Accounts)
-- ------------------------------------------------------------
CREATE TABLE `billing` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` VARCHAR(20) NOT NULL,
  `fee_description` VARCHAR(150) NOT NULL,
  `amount` DECIMAL(10, 2) NOT NULL,
  `status` ENUM('unpaid', 'paid', 'partially_paid') DEFAULT 'unpaid',
  `due_date` DATE NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_billing_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- SEED DATA INSERT STATEMENTS
-- ============================================================

-- 1. Seed Users (All default passwords are 'password123' via bcrypt hash)
INSERT INTO `users` (`id`, `email`, `password_hash`, `role`, `status`) VALUES
(1, 'student@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'student', 'active'),
(2, 'admin@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'admin', 'active'),
(3, 'records@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'records', 'active'),
(4, 'finance@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'finance', 'active'),
(5, 'admission@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'admission', 'active'),
(6, 'jose.cruz@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'student', 'active'),
(7, 'andrea.lim@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'student', 'active'),
(8, 'paolo.torres@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'student', 'active'),
(9, 'bianca.castillo@gnosis.edu.ph', '$2y$10$wE9K6tKlytT1GgIq8QG/i.H6Q2iO2Y3l5bF0lYp6f9y8dC/5s8j2e', 'student', 'active');

-- 2. Seed Students (Linked to their users)
INSERT INTO `students` (`id`, `user_id`, `student_id`, `full_name`, `program`, `year_level`, `section`, `shift`, `enrollment_status`, `enrolled_units`, `clearance`, `guardian_name`, `guardian_contact`, `emergency_name`, `emergency_contact`) VALUES
(1, 1, '2026-07831', 'Rosenthal, Maya', 'BSCS', '1st Year', 'BSCS-1A', 'Morning Shift', 'Enrolled', 21, 'Cleared', 'Rose Rosenthal', '0917-123-4567', 'Rose Rosenthal', '0917-123-4567'),
(2, 6, '2026-07832', 'Cruz, Jose R.', 'BSN', '2nd Year', 'BSN-2B', 'Morning Shift', 'Conditional', 24, 'Pending', 'Juan Cruz', '0917-111-2222', 'Juan Cruz', '0917-111-2222'),
(3, 7, '2025-06211', 'Lim, Andrea S.', 'BSA', '3rd Year', 'BSA-3A', 'Morning Shift', 'Enrolled', 18, 'Cleared', 'Arthur Lim', '0917-333-4444', 'Arthur Lim', '0917-333-4444'),
(4, 8, '2024-05190', 'Torres, Paolo M.', 'BSE', '4th Year', 'BSE-4C', 'Morning Shift', 'Dropped', 15, 'Finance Hold', 'Pedro Torres', '0917-555-6666', 'Pedro Torres', '0917-555-6666'),
(5, 9, '2023-04812', 'Castillo, Bianca R.', 'BSA', '4th Year', 'BSA-4A', 'Morning Shift', 'Enrolled', 15, 'Cleared', 'Beatriz Castillo', '0917-777-8888', 'Beatriz Castillo', '0917-777-8888');

-- 3. Seed Admission Applications (Matching root applications.json)
INSERT INTO `applications` (`id`, `application_no`, `name`, `program`, `date_applied`, `gwa`, `stage`, `status`, `waiver_type`, `waiver_details`, `remarks`, `file_path`) VALUES
(1, 'APP-2026-0001', 'Santos, Maria T.', 'BS Computer Science', 'Aug 10, 2026', 91.40, 'Document Verification', 'pending', NULL, NULL, '', NULL),
(2, 'APP-2026-0002', 'Reyes, John P.', 'BS Nursing', 'Aug 11, 2026', 88.70, 'Scholarship Screening', 'appeal', 'Scholarship Merit Waiver', 'Scholarship merit consideration waiver (88.7 GWA vs 90.0 for 50% partial scholarship). Strong science score (94.0). Admitted to course under open policy.', '', NULL),
(3, 'APP-2026-0003', 'Dela Cruz, Ana M.', 'BS Accountancy', 'Aug 12, 2026', 93.10, 'Payment Verification', 'approved', NULL, NULL, '', NULL),
(4, 'APP-2026-0004', 'Lopez, Carlo M.', 'BS Engineering', 'Aug 13, 2026', 86.20, 'Document Verification', 'incomplete', NULL, NULL, '', NULL),
(5, 'APP-2026-0005', 'Garcia, Rosa L.', 'BS Psychology', 'Aug 14, 2026', 89.50, 'Matriculated', 'approved', NULL, NULL, '', NULL);

-- 4. Seed Policies (Matching root policies.json)
INSERT INTO `policies` (`id`, `policy_key`, `policy_value`, `description`) VALUES
(1, 'min_gwa_general', '85.0', 'Minimum GWA cutoff for general degree courses'),
(2, 'min_gwa_nursing', '90.0', 'Minimum GWA cutoff for Nursing department admissions'),
(3, 'late_penalty', '500', 'Flat late payment penalty charge in PHP');

-- 5. Seed Faculty
INSERT INTO `faculty` (`id`, `faculty_id`, `full_name`, `credentials`, `department`, `employment_status`, `assigned_subjects`, `teaching_units`, `email`, `status`) VALUES
(1, 'FAC-001', 'Dela Cruz, Juan R.', 'PhD Computer Science', 'College of Computer Studies', 'fulltime', 'CS 101, CS 211, CS 301', 18, 'juan.delacruz@gnosis.edu.ph', 'active'),
(2, 'FAC-002', 'Aquino, Maria S.', 'MAN Nursing', 'College of Nursing', 'fulltime', 'NURS 101, NURS 102, NURS 201, NURS 202, NURS 203, NURS 204, NURS 205, NURS 206', 21, 'maria.aquino@gnosis.edu.ph', 'active'),
(3, 'FAC-041', 'Lim, Robert A.', 'CPA, MBA', 'College of Accountancy', 'parttime', 'ACCT 101', 6, 'robert.lim@gnosis.edu.ph', 'active');

-- 5. Seed Courses
INSERT INTO `courses` (`id`, `course_code`, `course_name`, `units`, `department`, `max_capacity`, `current_enrollment`, `status`) VALUES
(1, 'CS-101', 'Introduction to Computer Science', 3, 'College of Computer Studies', 40, 35, 'open'),
(2, 'CS-102', 'Computer Programming I', 3, 'College of Computer Studies', 40, 40, 'closed'),
(3, 'CS-201', 'Data Structures & Algorithms', 3, 'College of Computer Studies', 40, 48, 'expanded'),
(4, 'GE-101', 'Understanding the Self', 3, 'General Education Department', 50, 42, 'open'),
(5, 'NS-101', 'Fundamentals of Nursing I', 4, 'College of Nursing', 30, 28, 'open');

-- 6. Seed Schedules
INSERT INTO `schedules` (`id`, `course_id`, `section`, `faculty`, `room`, `day`, `time_slot`) VALUES
(1, 1, 'CS1A', 'Prof. Alan Turing', 'CLAB-1', 'MWF', '08:00 AM - 09:00 AM'),
(2, 2, 'CS1B', 'Prof. Grace Hopper', 'CLAB-2', 'TTH', '10:00 AM - 11:30 AM'),
(3, 3, 'CS2A', 'Prof. Donald Knuth', 'CLAB-3', 'MWF', '01:00 PM - 02:30 PM'),
(4, 4, 'GE1A', 'Prof. Socrates', 'R-302', 'MWF', '10:00 AM - 11:00 AM'),
(5, 5, 'NS1A', 'Prof. Florence Nightingale', 'NLAB-1', 'TTH', '08:00 AM - 10:00 AM');

-- 7. Seed Tickets
INSERT INTO `tickets` (`id`, `ticket_no`, `submitter_name`, `submitter_role`, `category`, `priority`, `details`, `status`) VALUES
(1, 'TKT-2051', 'Maya Rosenthal', 'Student', 'Technical Issue', 'High', 'Cannot access student transcript page and loading spins forever.', 'open'),
(2, 'TKT-2052', 'Santos, Maria T.', 'Student', 'Document Verification', 'Medium', 'Requesting an update on the verification status of my PSA birth certificate copy.', 'open'),
(3, 'TKT-2049', 'Dela Cruz, Ana M.', 'Student', 'Finance/Billing', 'Low', 'Inquired about potential three-month installment plans for the enrollment fee.', 'resolved');

-- 8. Seed Billing Records
INSERT INTO `billing` (`id`, `student_id`, `fee_description`, `amount`, `status`, `due_date`) VALUES
(1, '2026-07831', 'Tuition Fee - 1st Semester', 15000.00, 'unpaid', '2026-09-30'),
(2, '2026-07831', 'Miscellaneous School Fees', 3500.00, 'unpaid', '2026-09-30'),
(3, '2026-07831', 'Computer Laboratory Access Fee', 2000.00, 'unpaid', '2026-09-30');

/*
  # Sample Data for University Attendance System

  1. Sample Data
    - Staff members with different roles
    - Students from various faculties
    - Courses and lectures
    - Gateways and devices
    - Student NFC cards

  2. Test Accounts
    - Admin: admin@university.edu
    - Teacher: teacher@university.edu  
    - Security: security@university.edu
*/

-- Insert sample staff
INSERT INTO staff (staff_id, name, role, email, phone, department) VALUES
  ('ADM001', 'Dr. Sarah Wilson', 'admin', 'admin@university.edu', '+1234567890', 'Administration'),
  ('TCH001', 'Prof. Michael Chen', 'teacher', 'teacher@university.edu', '+1234567891', 'Computer Science'),
  ('TCH002', 'Dr. Emily Rodriguez', 'teacher', 'emily.rodriguez@university.edu', '+1234567892', 'Mathematics'),
  ('SEC001', 'John Security', 'security', 'security@university.edu', '+1234567893', 'Campus Security'),
  ('TCH003', 'Dr. Ahmed Hassan', 'teacher', 'ahmed.hassan@university.edu', '+1234567894', 'Engineering');

-- Insert sample gateways
INSERT INTO gateways (code, display_name, location, gateway_type, capacity) VALUES
  ('MAIN_GATE', 'Main Campus Gate', 'University Main Entrance', 'gate', NULL),
  ('NORTH_GATE', 'North Gate', 'North Campus Entrance', 'gate', NULL),
  ('CS_101', 'Computer Science Lab 101', 'Building A, Floor 1', 'classroom', 40),
  ('MATH_201', 'Mathematics Classroom 201', 'Building B, Floor 2', 'classroom', 60),
  ('ENG_301', 'Engineering Lab 301', 'Building C, Floor 3', 'classroom', 35);

-- Insert sample devices
INSERT INTO devices (device_code, device_name, owner, device_type, is_active) VALUES
  ('DEV001', 'Main Gate Scanner', 'Campus Security', 'scanner', true),
  ('DEV002', 'North Gate Scanner', 'Campus Security', 'scanner', true),
  ('DEV003', 'Prof Chen Mobile', 'Prof. Michael Chen', 'mobile', true),
  ('DEV004', 'Dr Rodriguez Tablet', 'Dr. Emily Rodriguez', 'tablet', true),
  ('DEV005', 'Security Mobile 1', 'John Security', 'mobile', true);

-- Insert sample courses
INSERT INTO courses (course_code, title, faculty, department, credits, semester, year) VALUES
  ('CS101', 'Introduction to Computer Science', 'Engineering', 'Computer Science', 3, 'Fall', '2024'),
  ('MATH201', 'Calculus II', 'Science', 'Mathematics', 4, 'Fall', '2024'),
  ('ENG301', 'Data Structures', 'Engineering', 'Computer Science', 3, 'Fall', '2024'),
  ('PHYS101', 'General Physics I', 'Science', 'Physics', 4, 'Fall', '2024'),
  ('CHEM101', 'General Chemistry', 'Science', 'Chemistry', 3, 'Fall', '2024');

-- Insert sample students
INSERT INTO students (student_id, first_name, last_name, faculty, department, email, phone) VALUES
  ('STU2024001', 'Alice', 'Johnson', 'Engineering', 'Computer Science', 'alice.johnson@student.edu', '+1234560001'),
  ('STU2024002', 'Bob', 'Smith', 'Science', 'Mathematics', 'bob.smith@student.edu', '+1234560002'),
  ('STU2024003', 'Carol', 'Davis', 'Engineering', 'Computer Science', 'carol.davis@student.edu', '+1234560003'),
  ('STU2024004', 'David', 'Wilson', 'Science', 'Physics', 'david.wilson@student.edu', '+1234560004'),
  ('STU2024005', 'Eva', 'Martinez', 'Science', 'Chemistry', 'eva.martinez@student.edu', '+1234560005'),
  ('STU2024006', 'Frank', 'Garcia', 'Engineering', 'Computer Science', 'frank.garcia@student.edu', '+1234560006'),
  ('STU2024007', 'Grace', 'Lee', 'Science', 'Mathematics', 'grace.lee@student.edu', '+1234560007'),
  ('STU2024008', 'Henry', 'Brown', 'Engineering', 'Computer Science', 'henry.brown@student.edu', '+1234560008');

-- Insert NFC cards for students
INSERT INTO cards (card_uid, student_id, is_active) VALUES
  ('NFC001234567890', (SELECT id FROM students WHERE student_id = 'STU2024001'), true),
  ('NFC001234567891', (SELECT id FROM students WHERE student_id = 'STU2024002'), true),
  ('NFC001234567892', (SELECT id FROM students WHERE student_id = 'STU2024003'), true),
  ('NFC001234567893', (SELECT id FROM students WHERE student_id = 'STU2024004'), true),
  ('NFC001234567894', (SELECT id FROM students WHERE student_id = 'STU2024005'), true),
  ('NFC001234567895', (SELECT id FROM students WHERE student_id = 'STU2024006'), true),
  ('NFC001234567896', (SELECT id FROM students WHERE student_id = 'STU2024007'), true),
  ('NFC001234567897', (SELECT id FROM students WHERE student_id = 'STU2024008'), true);

-- Insert sample lectures
INSERT INTO lectures (course_id, staff_id, gateway_id, title, start_time, end_time, status, max_attendance) VALUES
  (
    (SELECT id FROM courses WHERE course_code = 'CS101'),
    (SELECT id FROM staff WHERE staff_id = 'TCH001'),
    (SELECT id FROM gateways WHERE code = 'CS_101'),
    'Introduction to Programming',
    '2024-01-15 09:00:00+00:00',
    '2024-01-15 10:30:00+00:00',
    'completed',
    40
  ),
  (
    (SELECT id FROM courses WHERE course_code = 'MATH201'),
    (SELECT id FROM staff WHERE staff_id = 'TCH002'),
    (SELECT id FROM gateways WHERE code = 'MATH_201'),
    'Limits and Derivatives',
    '2024-01-15 11:00:00+00:00',
    '2024-01-15 12:30:00+00:00',
    'active',
    60
  ),
  (
    (SELECT id FROM courses WHERE course_code = 'ENG301'),
    (SELECT id FROM staff WHERE staff_id = 'TCH001'),
    (SELECT id FROM gateways WHERE code = 'ENG_301'),
    'Arrays and Linked Lists',
    '2024-01-15 14:00:00+00:00',
    '2024-01-15 15:30:00+00:00',
    'scheduled',
    35
  );

-- Insert sample attendance records
INSERT INTO attendance (student_id, card_id, lecture_id, gateway_id, device_id, scanned_at, status) VALUES
  -- Lecture attendance
  (
    (SELECT id FROM students WHERE student_id = 'STU2024001'),
    (SELECT id FROM cards WHERE card_uid = 'NFC001234567890'),
    (SELECT id FROM lectures WHERE title = 'Introduction to Programming'),
    (SELECT id FROM gateways WHERE code = 'CS_101'),
    (SELECT id FROM devices WHERE device_code = 'DEV003'),
    '2024-01-15 09:05:00+00:00',
    'present'
  ),
  (
    (SELECT id FROM students WHERE student_id = 'STU2024002'),
    (SELECT id FROM cards WHERE card_uid = 'NFC001234567891'),
    (SELECT id FROM lectures WHERE title = 'Introduction to Programming'),
    (SELECT id FROM gateways WHERE code = 'CS_101'),
    (SELECT id FROM devices WHERE device_code = 'DEV003'),
    '2024-01-15 09:10:00+00:00',
    'late'
  ),
  -- Gate entry records (no lecture_id)
  (
    (SELECT id FROM students WHERE student_id = 'STU2024001'),
    (SELECT id FROM cards WHERE card_uid = 'NFC001234567890'),
    NULL,
    (SELECT id FROM gateways WHERE code = 'MAIN_GATE'),
    (SELECT id FROM devices WHERE device_code = 'DEV001'),
    '2024-01-15 08:30:00+00:00',
    'present'
  ),
  (
    (SELECT id FROM students WHERE student_id = 'STU2024002'),
    (SELECT id FROM cards WHERE card_uid = 'NFC001234567891'),
    NULL,
    (SELECT id FROM gateways WHERE code = 'MAIN_GATE'),
    (SELECT id FROM devices WHERE device_code = 'DEV001'),
    '2024-01-15 08:45:00+00:00',
    'present'
  );
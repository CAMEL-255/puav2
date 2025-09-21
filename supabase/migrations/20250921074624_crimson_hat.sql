/*
  # University Attendance Management System Database Schema

  1. New Tables
    - `students` - Student information with profile photos
    - `cards` - NFC cards linked to students  
    - `staff` - Teachers and staff members
    - `courses` - Course catalog
    - `lectures` - Individual lecture sessions
    - `gateways` - Campus gates and classrooms
    - `devices` - NFC scanning devices
    - `attendance` - Attendance records (gate entry + lecture attendance)

  2. Security
    - Enable RLS on all tables
    - Add policies for role-based access control
    - Secure student data access

  3. Constraints
    - Unique student_id per lecture to prevent duplicates
    - Card UID uniqueness
    - Gateway and device code uniqueness
*/

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Students table
CREATE TABLE IF NOT EXISTS students (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id text UNIQUE NOT NULL,
  first_name text NOT NULL,
  last_name text NOT NULL,
  faculty text NOT NULL,
  department text NOT NULL,
  photo_url text,
  email text,
  phone text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- NFC Cards table
CREATE TABLE IF NOT EXISTS cards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  card_uid text UNIQUE NOT NULL,
  student_id uuid NOT NULL REFERENCES students(id) ON DELETE CASCADE,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Staff table (teachers, security, admin)
CREATE TABLE IF NOT EXISTS staff (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  staff_id text UNIQUE NOT NULL,
  name text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'teacher', 'security')),
  email text UNIQUE NOT NULL,
  phone text,
  department text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Courses table
CREATE TABLE IF NOT EXISTS courses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_code text UNIQUE NOT NULL,
  title text NOT NULL,
  faculty text NOT NULL,
  department text NOT NULL,
  credits integer DEFAULT 3,
  semester text,
  year text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Gateways table (classrooms, main gates)
CREATE TABLE IF NOT EXISTS gateways (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  display_name text NOT NULL,
  location text NOT NULL,
  gateway_type text DEFAULT 'classroom' CHECK (gateway_type IN ('gate', 'classroom')),
  capacity integer,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Devices table (NFC scanners/phones)
CREATE TABLE IF NOT EXISTS devices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  device_code text UNIQUE NOT NULL,
  device_name text NOT NULL,
  owner text,
  device_type text DEFAULT 'mobile' CHECK (device_type IN ('mobile', 'scanner', 'tablet')),
  is_active boolean DEFAULT true,
  last_seen timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Lectures table
CREATE TABLE IF NOT EXISTS lectures (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
  staff_id uuid NOT NULL REFERENCES staff(id) ON DELETE CASCADE,
  gateway_id uuid NOT NULL REFERENCES gateways(id) ON DELETE CASCADE,
  title text NOT NULL,
  start_time timestamptz NOT NULL,
  end_time timestamptz NOT NULL,
  status text DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'active', 'completed', 'cancelled')),
  max_attendance integer,
  notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Attendance table
CREATE TABLE IF NOT EXISTS attendance (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES students(id) ON DELETE CASCADE,
  card_id uuid NOT NULL REFERENCES cards(id) ON DELETE CASCADE,
  lecture_id uuid REFERENCES lectures(id) ON DELETE CASCADE,
  gateway_id uuid NOT NULL REFERENCES gateways(id) ON DELETE CASCADE,
  device_id uuid NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  scanned_at timestamptz DEFAULT now(),
  status text DEFAULT 'present' CHECK (status IN ('present', 'late', 'excused')),
  note text,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_students_student_id ON students(student_id);
CREATE INDEX IF NOT EXISTS idx_cards_card_uid ON cards(card_uid);
CREATE INDEX IF NOT EXISTS idx_cards_student_id ON cards(student_id);
CREATE INDEX IF NOT EXISTS idx_staff_email ON staff(email);
CREATE INDEX IF NOT EXISTS idx_attendance_student_lecture ON attendance(student_id, lecture_id);
CREATE INDEX IF NOT EXISTS idx_attendance_scanned_at ON attendance(scanned_at);
CREATE INDEX IF NOT EXISTS idx_lectures_start_time ON lectures(start_time);

-- Add unique constraint to prevent duplicate attendance per lecture
ALTER TABLE attendance ADD CONSTRAINT unique_student_lecture 
  UNIQUE(student_id, lecture_id);

-- Enable Row Level Security
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE lectures ENABLE ROW LEVEL SECURITY;
ALTER TABLE gateways ENABLE ROW LEVEL SECURITY;
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Students: readable by authenticated users, writable by admin
CREATE POLICY "Students readable by authenticated users"
  ON students FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Students writable by admin"
  ON students FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );

-- Cards: readable by authenticated users, writable by admin
CREATE POLICY "Cards readable by authenticated users"
  ON cards FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Cards writable by admin"
  ON cards FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );

-- Staff: readable by authenticated users, writable by admin
CREATE POLICY "Staff readable by authenticated users"
  ON staff FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Staff writable by admin"
  ON staff FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );

-- Courses: readable by authenticated users, writable by admin/teacher
CREATE POLICY "Courses readable by authenticated users"
  ON courses FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Courses writable by admin and teachers"
  ON courses FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role IN ('admin', 'teacher')
    )
  );

-- Lectures: readable by authenticated users, writable by admin/teacher
CREATE POLICY "Lectures readable by authenticated users"
  ON lectures FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Lectures writable by admin and teachers"
  ON lectures FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role IN ('admin', 'teacher')
    )
  );

-- Gateways: readable by authenticated users, writable by admin
CREATE POLICY "Gateways readable by authenticated users"
  ON gateways FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Gateways writable by admin"
  ON gateways FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );

-- Devices: readable by authenticated users, writable by admin
CREATE POLICY "Devices readable by authenticated users"
  ON devices FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Devices writable by admin"
  ON devices FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );

-- Attendance: readable by authenticated users, insertable by all roles
CREATE POLICY "Attendance readable by authenticated users"
  ON attendance FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Attendance insertable by authenticated users"
  ON attendance FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Attendance updatable by admin"
  ON attendance FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM staff 
      WHERE staff.email = auth.email() 
      AND staff.role = 'admin'
    )
  );
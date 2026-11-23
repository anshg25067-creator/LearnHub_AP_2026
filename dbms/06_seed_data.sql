BEGIN;

-- 1. Users: 100 teachers, 20 admins, 1,880 students.
INSERT INTO users (full_name, email, password_hash, role, bio)
SELECT
    'User ' || n,
    'user' || n || '@learnhub.test',
    'synthetic_hash_' || n,
    CASE
        WHEN n <= 100 THEN 'teacher'
        WHEN n <= 120 THEN 'admin'
        ELSE 'student'
    END,
    'Synthetic benchmark user ' || n
FROM generate_series(1, 2000) AS n;

-- 2. Courses: dynamically use actual teacher IDs.
WITH teachers AS (
    SELECT user_id,
           ROW_NUMBER() OVER (ORDER BY user_id) AS rn
    FROM users
    WHERE role = 'teacher'
)
INSERT INTO courses (teacher_id, title, description, price, course_status)
SELECT
    t.user_id,
    'Course ' || n,
    'Synthetic benchmark course ' || n,
    (n % 20) * 250,
    CASE WHEN n % 10 = 0 THEN 'draft' ELSE 'published' END
FROM generate_series(1, 300) AS n
JOIN teachers t ON t.rn = 1 + ((n - 1) % 100);

-- 3. Lessons: 20 per course.
INSERT INTO lessons (
    course_id, title, description, content_url,
    duration_seconds, lesson_order
)
SELECT
    c.course_id,
    'Lesson ' || l,
    'Synthetic lesson ' || l,
    'https://learnhub.test/course/' || c.course_id || '/lesson/' || l,
    300 + (l * 60),
    l
FROM courses c
CROSS JOIN generate_series(1, 20) AS l;

-- 4. Enrollments: dynamically use actual student and course IDs.
WITH students AS (
    SELECT user_id,
           ROW_NUMBER() OVER (ORDER BY user_id) AS rn
    FROM users
    WHERE role = 'student'
),
course_list AS (
    SELECT course_id,
           ROW_NUMBER() OVER (ORDER BY course_id) AS rn
    FROM courses
)
INSERT INTO enrollments (student_id, course_id, enrollment_status)
SELECT
    s.user_id,
    c.course_id,
    CASE
        WHEN n % 10 = 0 THEN 'completed'
        WHEN n % 15 = 0 THEN 'cancelled'
        ELSE 'active'
    END
FROM generate_series(1, 5000) AS n
JOIN students s ON s.rn = 1 + ((n - 1) % 1880)
JOIN course_list c ON c.rn = 1 + ((n - 1) % 300);

-- 5. Payments.
INSERT INTO payments (
    enrollment_id, amount, currency,
    payment_method, transaction_reference,
    payment_status, paid_at
)
SELECT
    e.enrollment_id,
    500 + (e.course_id % 20) * 250,
    'INR',
    CASE e.enrollment_id % 5
        WHEN 0 THEN 'UPI'
        WHEN 1 THEN 'card'
        WHEN 2 THEN 'net_banking'
        WHEN 3 THEN 'wallet'
        ELSE 'other'
    END,
    'SYNTH-PAY-' || e.enrollment_id,
    CASE WHEN e.enrollment_id % 10 = 0
         THEN 'failed' ELSE 'successful' END,
    CASE WHEN e.enrollment_id % 10 = 0
         THEN NULL
         ELSE CURRENT_TIMESTAMP -
              (e.enrollment_id % 365) * INTERVAL '1 day'
    END
FROM enrollments e;

-- 6. Reviews: approximately one-third of enrollments.
INSERT INTO reviews (enrollment_id, rating, review_text)
SELECT
    enrollment_id,
    1 + (enrollment_id % 5),
    'Synthetic review for enrollment ' || enrollment_id
FROM enrollments
WHERE enrollment_id % 3 = 0;

-- 7. Learning progress: use the actual lesson belonging to each course.
INSERT INTO learning_progress (
    enrollment_id, course_id, lesson_id,
    progress_status, watched_seconds, completed_at
)
SELECT
    e.enrollment_id,
    e.course_id,
    l.lesson_id,
    CASE
        WHEN e.enrollment_id % 3 = 0 THEN 'completed'
        WHEN e.enrollment_id % 3 = 1 THEN 'in_progress'
        ELSE 'not_started'
    END,
    (e.enrollment_id % 20) * 60,
    CASE WHEN e.enrollment_id % 3 = 0
         THEN CURRENT_TIMESTAMP ELSE NULL END
FROM enrollments e
JOIN lessons l
    ON l.course_id = e.course_id
   AND l.lesson_order = 1 + ((e.enrollment_id - 1) % 20);

COMMIT;

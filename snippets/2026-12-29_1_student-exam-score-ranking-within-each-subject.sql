-- Title: Student Exam Score Ranking Within Each Subject

-- Business Question: Rank students by their exam scores within each subject.
-- Show each student's score along with ROW_NUMBER (unique rank), RANK (tied ranks), 
-- and DENSE_RANK (no gaps after ties) to understand different ranking behaviors.
-- Technique: ROW_NUMBER, RANK, DENSE_RANK window functions partitioned by subject.

CREATE TABLE exam_scores (
  student_id INTEGER,
  student_name TEXT,
  subject TEXT,
  score INTEGER
);

INSERT INTO exam_scores VALUES
  (1, 'Alice', 'Math', 95),
  (2, 'Bob', 'Math', 95),
  (3, 'Charlie', 'Math', 88),
  (4, 'Diana', 'Math', 88),
  (5, 'Eve', 'Math', 76),
  (6, 'Frank', 'Science', 92),
  (7, 'Grace', 'Science', 85),
  (8, 'Henry', 'Science', 85),
  (9, 'Ivy', 'Science', 85),
  (10, 'Jack', 'Science', 79),
  (11, 'Karen', 'History', 90),
  (12, 'Leo', 'History', 90);

SELECT
  subject,
  student_name,
  score,
  ROW_NUMBER() OVER (PARTITION BY subject ORDER BY score DESC) AS row_num,
  RANK() OVER (PARTITION BY subject ORDER BY score DESC) AS rank_pos,
  DENSE_RANK() OVER (PARTITION BY subject ORDER BY score DESC) AS dense_rank_pos
FROM exam_scores
ORDER BY subject, score DESC;

-- Result (verified in SQLite):
-- subject | student_name | score | row_num | rank_pos | dense_rank_pos
-- History | Karen | 90 | 1 | 1 | 1
-- History | Leo | 90 | 2 | 1 | 1
-- Math | Alice | 95 | 1 | 1 | 1
-- Math | Bob | 95 | 2 | 1 | 1
-- Math | Charlie | 88 | 3 | 3 | 2
-- Math | Diana | 88 | 4 | 3 | 2
-- Math | Eve | 76 | 5 | 5 | 3
-- Science | Frank | 92 | 1 | 1 | 1
-- Science | Grace | 85 | 2 | 2 | 2
-- Science | Henry | 85 | 3 | 2 | 2
-- Science | Ivy | 85 | 4 | 2 | 2
-- Science | Jack | 79 | 5 | 5 | 3

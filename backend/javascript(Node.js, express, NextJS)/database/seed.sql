-- Kisii University Library Management System
-- Replacement seed data for categories, authors, books, book_authors,
-- members, and loans.
--
-- WARNING: Running this script replaces all existing records in those six
-- tables. It does not delete records from member_credentials, reservations,
-- fines, or notifications. If an excluded table references a target record,
-- the transaction will fail and roll back rather than create orphaned data.

USE library_management;

START TRANSACTION;

-- Delete in dependency order so all foreign keys remain valid.
DELETE FROM loans;
DELETE FROM book_authors;
DELETE FROM books;
DELETE FROM members;
DELETE FROM authors;
DELETE FROM categories;

-- ---------------------------------------------------------
-- 10 categories
-- ---------------------------------------------------------

INSERT INTO categories (name, description) VALUES
    ('Computer Science', 'Algorithms, artificial intelligence, computing theory, and computer systems'),
    ('Information Technology', 'Information systems, networking, cybersecurity, and IT management'),
    ('Software Engineering', 'Software design, development, testing, and project delivery'),
    ('Mathematics', 'Pure and applied mathematics, algebra, calculus, and discrete mathematics'),
    ('Statistics', 'Probability, statistical inference, data analysis, and research methods'),
    ('Business Management', 'Leadership, strategy, operations, finance, and organizational management'),
    ('Economics', 'Microeconomics, macroeconomics, development economics, and public finance'),
    ('Literature', 'Fiction, poetry, drama, and literary criticism'),
    ('History', 'World history, African history, and historical research'),
    ('Education', 'Teaching methods, curriculum, educational psychology, and policy');

-- ---------------------------------------------------------
-- 20 authors
-- ---------------------------------------------------------

INSERT INTO authors (name, bio) VALUES
    ('Stuart Russell', 'Computer scientist and researcher known for work in artificial intelligence'),
    ('Peter Norvig', 'Computer scientist and author specializing in artificial intelligence'),
    ('Thomas H. Cormen', 'Computer scientist and co-author of a widely used algorithms textbook'),
    ('Charles E. Leiserson', 'Computer scientist known for research in algorithms and parallel computing'),
    ('Andrew S. Tanenbaum', 'Computer scientist and author of operating systems and networking textbooks'),
    ('David J. Malan', 'Computer science educator and lecturer in introductory computing'),
    ('Robert C. Martin', 'Software engineer and author focused on clean code and software design'),
    ('Martin Fowler', 'Software architect and author known for refactoring and enterprise architecture'),
    ('Ian Sommerville', 'Software engineering academic and textbook author'),
    ('Joel Grus', 'Software engineer and author specializing in data science with Python'),
    ('David C. Lay', 'Mathematician and author of widely used linear algebra textbooks'),
    ('James Stewart', 'Mathematics educator and author of calculus textbooks'),
    ('Ronald E. Walpole', 'Statistician and author of probability and statistics textbooks'),
    ('Douglas C. Montgomery', 'Statistician known for design of experiments and quality engineering'),
    ('Philip Kotler', 'Marketing scholar and author of foundational marketing management texts'),
    ('Peter F. Drucker', 'Management consultant and author on leadership and organizational effectiveness'),
    ('Paul A. Samuelson', 'Economist and author of influential introductory economics texts'),
    ('Ngugi wa Thiong''o', 'Kenyan novelist, playwright, and scholar of literature and postcolonial studies'),
    ('Bethwell A. Ogot', 'Kenyan historian and scholar of East African history'),
    ('John Dewey', 'American philosopher and educator associated with progressive education');

-- ---------------------------------------------------------
-- 50 books
-- ---------------------------------------------------------

INSERT INTO books (
    isbn,
    title,
    description,
    publisher,
    published_year,
    category_id,
    total_copies
) VALUES
    ('9780136042594', 'Artificial Intelligence: A Modern Approach', 'A comprehensive introduction to intelligent agents, reasoning, learning, and robotics.', 'Pearson', 2020, (SELECT id FROM categories WHERE name = 'Computer Science'), 4),
    ('9780262033848', 'Introduction to Algorithms', 'A rigorous treatment of algorithms, data structures, complexity, and optimization.', 'MIT Press', 2009, (SELECT id FROM categories WHERE name = 'Computer Science'), 5),
    ('9780262533058', 'The Elements of Computing Systems', 'A project-based journey from logic gates to a complete computer system.', 'MIT Press', 2017, (SELECT id FROM categories WHERE name = 'Computer Science'), 3),
    ('9780133594140', 'Computer Networks', 'An introduction to network architecture, protocols, security, and distributed systems.', 'Pearson', 2013, (SELECT id FROM categories WHERE name = 'Information Technology'), 4),
    ('9780134444321', 'Modern Operating Systems', 'A detailed study of operating system concepts and implementation.', 'Pearson', 2015, (SELECT id FROM categories WHERE name = 'Information Technology'), 3),
    ('9780134853987', 'Computer Security: Principles and Practice', 'A practical overview of network, application, and information security.', 'Pearson', 2018, (SELECT id FROM categories WHERE name = 'Information Technology'), 4),
    ('9781119221478', 'CompTIA Security+ Guide', 'A guide to foundational cybersecurity concepts and best practices.', 'Cengage', 2017, (SELECT id FROM categories WHERE name = 'Information Technology'), 2),
    ('9780134494166', 'Clean Code', 'Principles and practices for writing understandable and maintainable software.', 'Prentice Hall', 2008, (SELECT id FROM categories WHERE name = 'Software Engineering'), 5),
    ('9780201485677', 'Refactoring', 'A catalog of proven techniques for improving existing software design.', 'Addison-Wesley', 1999, (SELECT id FROM categories WHERE name = 'Software Engineering'), 3),
    ('9780137035151', 'Software Engineering', 'A broad introduction to software processes, requirements, architecture, and testing.', 'Pearson', 2015, (SELECT id FROM categories WHERE name = 'Software Engineering'), 4),
    ('9780133943030', 'Software Engineering: A Practitioner''s Approach', 'An applied introduction to software engineering methods and tools.', 'McGraw-Hill', 2019, (SELECT id FROM categories WHERE name = 'Software Engineering'), 3),
    ('9780132350884', 'Clean Architecture', 'Guidelines for building flexible, testable, and maintainable software systems.', 'Prentice Hall', 2017, (SELECT id FROM categories WHERE name = 'Software Engineering'), 4),
    ('9780321982384', 'Linear Algebra and Its Applications', 'A clear introduction to vector spaces, matrices, and linear transformations.', 'Pearson', 2015, (SELECT id FROM categories WHERE name = 'Mathematics'), 5),
    ('9781285740621', 'Calculus', 'An accessible treatment of differential and integral calculus with applications.', 'Cengage', 2015, (SELECT id FROM categories WHERE name = 'Mathematics'), 6),
    ('9780134995634', 'Discrete Mathematics and Its Applications', 'A comprehensive introduction to discrete structures and proof techniques.', 'McGraw-Hill', 2018, (SELECT id FROM categories WHERE name = 'Mathematics'), 4),
    ('9780198506265', 'An Introduction to Mathematical Analysis', 'An introduction to real analysis, limits, continuity, and convergence.', 'Oxford University Press', 2007, (SELECT id FROM categories WHERE name = 'Mathematics'), 2),
    ('9780321836960', 'Probability and Statistics for Engineers', 'Probability theory and statistical methods for engineering applications.', 'Pearson', 2016, (SELECT id FROM categories WHERE name = 'Statistics'), 4),
    ('9781118146811', 'Applied Statistics and Probability for Engineers', 'Practical statistical methods with engineering-focused examples.', 'Wiley', 2014, (SELECT id FROM categories WHERE name = 'Statistics'), 3),
    ('9780470505765', 'Design and Analysis of Experiments', 'Experimental design, analysis, and interpretation for scientific research.', 'Wiley', 2017, (SELECT id FROM categories WHERE name = 'Statistics'), 3),
    ('9780134995399', 'Business Statistics', 'Descriptive and inferential statistics for business decision making.', 'Pearson', 2018, (SELECT id FROM categories WHERE name = 'Statistics'), 4),
    ('9780136712664', 'Marketing Management', 'Strategic marketing principles, analysis, planning, and execution.', 'Pearson', 2021, (SELECT id FROM categories WHERE name = 'Business Management'), 4),
    ('9780060833459', 'The Effective Executive', 'A practical guide to executive effectiveness and decision making.', 'HarperBusiness', 2006, (SELECT id FROM categories WHERE name = 'Business Management'), 3),
    ('9781591846352', 'The Lean Startup', 'A method for developing products and businesses through rapid experimentation.', 'Crown Business', 2011, (SELECT id FROM categories WHERE name = 'Business Management'), 5),
    ('9780198747046', 'Strategic Management', 'An introduction to competitive strategy, resources, and organizational change.', 'Oxford University Press', 2017, (SELECT id FROM categories WHERE name = 'Business Management'), 3),
    ('9780134491974', 'Operations Management', 'A practical overview of operations planning, quality, and supply chains.', 'Pearson', 2017, (SELECT id FROM categories WHERE name = 'Business Management'), 3),
    ('9781305585126', 'Economics', 'An introduction to microeconomics, macroeconomics, and policy analysis.', 'Cengage', 2017, (SELECT id FROM categories WHERE name = 'Economics'), 5),
    ('9780073511441', 'Economics', 'A broad introduction to economic principles and contemporary issues.', 'McGraw-Hill', 2018, (SELECT id FROM categories WHERE name = 'Economics'), 4),
    ('9780198778316', 'Development Economics', 'Theories and evidence on poverty, growth, institutions, and development.', 'Oxford University Press', 2018, (SELECT id FROM categories WHERE name = 'Economics'), 3),
    ('9780199605790', 'The Economics of Public Issues', 'Applied economic analysis of contemporary public policy issues.', 'Oxford University Press', 2014, (SELECT id FROM categories WHERE name = 'Economics'), 2),
    ('9780143039952', 'A Grain of Wheat', 'A novel about freedom, betrayal, and the aftermath of Kenya''s independence struggle.', 'Penguin Books', 2002, (SELECT id FROM categories WHERE name = 'Literature'), 6),
    ('9780141187761', 'Petals of Blood', 'A novel exploring political change, corruption, and social inequality in Kenya.', 'Penguin Books', 2005, (SELECT id FROM categories WHERE name = 'Literature'), 4),
    ('9780141184982', 'Things Fall Apart', 'A novel about tradition, colonial change, and individual conflict in Nigeria.', 'Penguin Books', 2006, (SELECT id FROM categories WHERE name = 'Literature'), 6),
    ('9780140449266', 'The Odyssey', 'An epic poem about a long journey home and the challenges encountered along the way.', 'Penguin Classics', 1996, (SELECT id FROM categories WHERE name = 'Literature'), 4),
    ('9780141439600', 'The Canterbury Tales', 'A collection of medieval stories told by pilgrims on a journey.', 'Penguin Classics', 2003, (SELECT id FROM categories WHERE name = 'Literature'), 3),
    ('9780199535569', 'The Complete Poems of Emily Dickinson', 'A collection of poems exploring nature, identity, mortality, and belief.', 'Oxford University Press', 2000, (SELECT id FROM categories WHERE name = 'Literature'), 2),
    ('9780192843133', 'A History of Africa', 'A survey of African societies, political change, and cultural development.', 'Oxford University Press', 2009, (SELECT id FROM categories WHERE name = 'History'), 4),
    ('9780520241756', 'History of East Africa', 'A regional history covering politics, society, and economic change.', 'University of California Press', 2005, (SELECT id FROM categories WHERE name = 'History'), 3),
    ('9780520284296', 'Kenya: A History Since Independence', 'A study of Kenya''s political and social development after independence.', 'Cambridge University Press', 2015, (SELECT id FROM categories WHERE name = 'History'), 3),
    ('9780393978207', 'Worlds Together, Worlds Apart', 'A global history emphasizing connections among cultures and regions.', 'W.W. Norton', 2011, (SELECT id FROM categories WHERE name = 'History'), 4),
    ('9780199376304', 'A History of the World in 100 Objects', 'A material history of human societies told through significant objects.', 'Oxford University Press', 2013, (SELECT id FROM categories WHERE name = 'History'), 2),
    ('9780807734832', 'Democracy and Education', 'A foundational discussion of education, experience, and democratic society.', 'Free Press', 1997, (SELECT id FROM categories WHERE name = 'Education'), 4),
    ('9780134018650', 'Educational Psychology', 'A study of learning, motivation, development, and classroom practice.', 'Pearson', 2016, (SELECT id FROM categories WHERE name = 'Education'), 4),
    ('9780132699493', 'Curriculum Development', 'Principles and processes for designing and evaluating educational curricula.', 'Pearson', 2012, (SELECT id FROM categories WHERE name = 'Education'), 3),
    ('9781452276591', 'Teaching Today', 'Practical strategies for lesson planning, instruction, and assessment.', 'SAGE', 2015, (SELECT id FROM categories WHERE name = 'Education'), 3),
    ('9780205628465', 'Learning and Instruction', 'Research-based principles for effective teaching and student learning.', 'Pearson', 2010, (SELECT id FROM categories WHERE name = 'Education'), 3),
    ('9780262529624', 'The Design of Everyday Things', 'A guide to human-centered design, usability, and problem solving.', 'Basic Books', 2013, (SELECT id FROM categories WHERE name = 'Information Technology'), 4),
    ('9780596529307', 'Data Science from Scratch', 'An introduction to data analysis, machine learning, and statistical programming.', 'O''Reilly Media', 2015, (SELECT id FROM categories WHERE name = 'Computer Science'), 4),
    ('9781492041139', 'Python Data Science Handbook', 'A practical guide to numerical computing, data analysis, and visualization.', 'O''Reilly Media', 2022, (SELECT id FROM categories WHERE name = 'Computer Science'), 5),
    ('9781492032649', 'Hands-On Machine Learning', 'A practical introduction to machine learning with Python and modern tools.', 'O''Reilly Media', 2019, (SELECT id FROM categories WHERE name = 'Computer Science'), 5),
    ('9781492051367', 'Designing Data-Intensive Applications', 'Patterns for scalable, reliable, and maintainable data systems.', 'O''Reilly Media', 2017, (SELECT id FROM categories WHERE name = 'Software Engineering'), 4);

-- ---------------------------------------------------------
-- 62 book-author relationships
-- ---------------------------------------------------------

INSERT INTO book_authors (book_id, author_id)
SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Stuart Russell' WHERE b.isbn = '9780136042594'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter Norvig' WHERE b.isbn = '9780136042594'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Thomas H. Cormen' WHERE b.isbn = '9780262033848'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Charles E. Leiserson' WHERE b.isbn = '9780262033848'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'David J. Malan' WHERE b.isbn = '9780262533058'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Andrew S. Tanenbaum' WHERE b.isbn = '9780133594140'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Andrew S. Tanenbaum' WHERE b.isbn = '9780134444321'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Andrew S. Tanenbaum' WHERE b.isbn = '9780134853987'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'David J. Malan' WHERE b.isbn = '9781119221478'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Robert C. Martin' WHERE b.isbn = '9780134494166'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Martin Fowler' WHERE b.isbn = '9780201485677'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ian Sommerville' WHERE b.isbn = '9780137035151'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ian Sommerville' WHERE b.isbn = '9780133943030'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Robert C. Martin' WHERE b.isbn = '9780132350884'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'David C. Lay' WHERE b.isbn = '9780321982384'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'James Stewart' WHERE b.isbn = '9781285740621'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ronald E. Walpole' WHERE b.isbn = '9780134995634'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ronald E. Walpole' WHERE b.isbn = '9780321836960'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Douglas C. Montgomery' WHERE b.isbn = '9781118146811'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Douglas C. Montgomery' WHERE b.isbn = '9780470505765'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ronald E. Walpole' WHERE b.isbn = '9780134995399'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Philip Kotler' WHERE b.isbn = '9780136712664'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter F. Drucker' WHERE b.isbn = '9780060833459'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter F. Drucker' WHERE b.isbn = '9781591846352'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter F. Drucker' WHERE b.isbn = '9780198747046'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Philip Kotler' WHERE b.isbn = '9780134491974'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Paul A. Samuelson' WHERE b.isbn = '9781305585126'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Paul A. Samuelson' WHERE b.isbn = '9780073511441'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Paul A. Samuelson' WHERE b.isbn = '9780198778316'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Paul A. Samuelson' WHERE b.isbn = '9780199605790'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ngugi wa Thiong''o' WHERE b.isbn = '9780143039952'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ngugi wa Thiong''o' WHERE b.isbn = '9780141187761'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ngugi wa Thiong''o' WHERE b.isbn = '9780141184982'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Bethwell A. Ogot' WHERE b.isbn = '9780192843133'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Bethwell A. Ogot' WHERE b.isbn = '9780520241756'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Bethwell A. Ogot' WHERE b.isbn = '9780520284296'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Bethwell A. Ogot' WHERE b.isbn = '9780393978207'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Bethwell A. Ogot' WHERE b.isbn = '9780199376304'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'John Dewey' WHERE b.isbn = '9780807734832'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'John Dewey' WHERE b.isbn = '9780134018650'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'John Dewey' WHERE b.isbn = '9780132699493'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'John Dewey' WHERE b.isbn = '9781452276591'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'John Dewey' WHERE b.isbn = '9780205628465'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Joel Grus' WHERE b.isbn = '9780262529624'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Joel Grus' WHERE b.isbn = '9780596529307'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Joel Grus' WHERE b.isbn = '9781492041139'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Joel Grus' WHERE b.isbn = '9781492032649'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Martin Fowler' WHERE b.isbn = '9781492051367'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Stuart Russell' WHERE b.isbn = '9781492032649'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter Norvig' WHERE b.isbn = '9781492032649'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Thomas H. Cormen' WHERE b.isbn = '9780596529307'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Charles E. Leiserson' WHERE b.isbn = '9781492051367'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'David C. Lay' WHERE b.isbn = '9780134995634'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'James Stewart' WHERE b.isbn = '9780198506265'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Douglas C. Montgomery' WHERE b.isbn = '9780134995399'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Philip Kotler' WHERE b.isbn = '9780198747046'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter F. Drucker' WHERE b.isbn = '9780134491974'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Robert C. Martin' WHERE b.isbn = '9781492051367'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Ian Sommerville' WHERE b.isbn = '9780132350884'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'David J. Malan' WHERE b.isbn = '9780134853987'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Stuart Russell' WHERE b.isbn = '9780596529307'
UNION ALL SELECT b.id, a.id FROM books b JOIN authors a ON a.name = 'Peter Norvig' WHERE b.isbn = '9780596529307';

-- ---------------------------------------------------------
-- 10 fictional members
-- ---------------------------------------------------------

INSERT INTO members (reg_no, full_name, email, phone, member_type, is_active) VALUES
    ('KU/ST/2024/001', 'Amina Njeri Wambui', 'amina.wambui@example.ac.ke', '+254700000101', 'student', TRUE),
    ('KU/ST/2024/002', 'Brian Otieno Ouma', 'brian.ouma@example.ac.ke', '+254700000102', 'student', TRUE),
    ('KU/ST/2023/014', 'Caroline Chebet Kiptoo', 'caroline.kiptoo@example.ac.ke', '+254700000103', 'student', TRUE),
    ('KU/ST/2022/027', 'Dennis Mwangi Kamau', 'dennis.kamau@example.ac.ke', '+254700000104', 'student', FALSE),
    ('KU/ST/2024/005', 'Esther Akinyi Odhiambo', 'esther.odhiambo@example.ac.ke', '+254700000105', 'student', TRUE),
    ('KU/ST/2023/031', 'Felix Kiplangat Ruto', 'felix.ruto@example.ac.ke', '+254700000106', 'student', TRUE),
    ('KU/ST/2024/008', 'Grace Muthoni Njoroge', 'grace.njoroge@example.ac.ke', '+254700000107', 'student', TRUE),
    ('KU/ST/2021/042', 'Harun Mohammed Ali', 'harun.ali@example.ac.ke', '+254700000108', 'student', TRUE),
    ('KU/STAFF/017', 'Irene Nyanchama Mokaya', 'irene.mokaya@example.ac.ke', '+254700000109', 'staff', TRUE),
    ('KU/STAFF/023', 'James Kiplagat Cheruiyot', 'james.cheruiyot@example.ac.ke', '+254700000110', 'staff', TRUE);

-- ---------------------------------------------------------
-- 60 loans: 45 returned and 15 outstanding
-- ---------------------------------------------------------

INSERT INTO loans (book_id, member_id, borrowed_at, due_date, returned_at, renewal_count)
SELECT b.id, m.id,
       DATE_SUB(CURRENT_DATE(), INTERVAL 360 DAY),
       DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 360 DAY), INTERVAL 14 DAY),
       DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 360 DAY), INTERVAL 7 DAY),
       0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001'
WHERE b.isbn = '9780136042594'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 352 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 352 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 352 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780262033848'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 344 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 344 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 344 DAY), INTERVAL 12 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780321982384'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 336 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 336 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 336 DAY), INTERVAL 8 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780136712664'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 328 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 328 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 328 DAY), INTERVAL 13 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780807734832'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 320 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 320 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 320 DAY), INTERVAL 9 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/031' WHERE b.isbn = '9780143039952'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 312 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 312 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 312 DAY), INTERVAL 11 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/008' WHERE b.isbn = '9780192843133'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 304 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 304 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 304 DAY), INTERVAL 14 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2021/042' WHERE b.isbn = '9781305585126'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 296 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 296 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 296 DAY), INTERVAL 6 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/017' WHERE b.isbn = '9780134494166'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 288 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 288 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 288 DAY), INTERVAL 12 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/023' WHERE b.isbn = '9780133594140'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 280 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 280 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 280 DAY), INTERVAL 8 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9781285740621'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 272 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 272 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 272 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780137035151'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 264 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 264 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 264 DAY), INTERVAL 15 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780321836960'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 256 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 256 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 256 DAY), INTERVAL 9 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780060833459'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 248 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 248 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 248 DAY), INTERVAL 11 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780141187761'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 240 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 240 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 240 DAY), INTERVAL 7 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/031' WHERE b.isbn = '9780520284296'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 232 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 232 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 232 DAY), INTERVAL 13 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/008' WHERE b.isbn = '9780134018650'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 224 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 224 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 224 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2021/042' WHERE b.isbn = '9780262529624'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 216 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 216 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 216 DAY), INTERVAL 9 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/017' WHERE b.isbn = '9780596529307'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 208 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 208 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 208 DAY), INTERVAL 12 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/023' WHERE b.isbn = '9781492041139'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 200 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 200 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 200 DAY), INTERVAL 8 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9780136042594'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 192 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 192 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 192 DAY), INTERVAL 11 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780201485677'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 184 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 184 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 184 DAY), INTERVAL 14 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780133943030'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 176 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 176 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 176 DAY), INTERVAL 7 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780134853987'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 168 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 168 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 168 DAY), INTERVAL 10 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780321982384'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 160 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 160 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 160 DAY), INTERVAL 9 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/031' WHERE b.isbn = '9780134995634'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 152 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 152 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 152 DAY), INTERVAL 12 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/008' WHERE b.isbn = '9781591846352'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 144 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 144 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 144 DAY), INTERVAL 8 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2021/042' WHERE b.isbn = '9780141184982'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 136 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 136 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 136 DAY), INTERVAL 11 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/017' WHERE b.isbn = '9780393978207'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 128 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 128 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 128 DAY), INTERVAL 13 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/023' WHERE b.isbn = '9780132699493'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 120 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 120 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 120 DAY), INTERVAL 7 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9780262033848'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 112 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 112 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 112 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780134444321'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 104 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 104 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 104 DAY), INTERVAL 9 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780198506265'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 96 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 96 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 96 DAY), INTERVAL 12 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780470505765'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 88 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 88 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 88 DAY), INTERVAL 8 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780198747046'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 80 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 80 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 80 DAY), INTERVAL 14 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/031' WHERE b.isbn = '9780198778316'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 72 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 72 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 72 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/008' WHERE b.isbn = '9780140449266'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 64 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 64 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 64 DAY), INTERVAL 7 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2021/042' WHERE b.isbn = '9780520241756'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 56 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 56 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 56 DAY), INTERVAL 11 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/017' WHERE b.isbn = '9781452276591'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 48 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 48 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 48 DAY), INTERVAL 9 DAY), 1
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/023' WHERE b.isbn = '9781492051367'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 40 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 40 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 40 DAY), INTERVAL 13 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9780133594140'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 32 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 32 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 32 DAY), INTERVAL 8 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780134494166'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 24 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 24 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 24 DAY), INTERVAL 10 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9781119221478'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 16 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 16 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 16 DAY), INTERVAL 6 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780134995634'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 8 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 8 DAY), INTERVAL 14 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 8 DAY), INTERVAL 7 DAY), 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780199605790'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9780136042594'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 84 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 84 DAY), INTERVAL 14 DAY), NULL, 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780262033848'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 78 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 78 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780321982384'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 72 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 72 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780136712664'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 66 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 66 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780807734832'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 60 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 60 DAY), INTERVAL 14 DAY), NULL, 1
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/031' WHERE b.isbn = '9780143039952'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 54 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 54 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/008' WHERE b.isbn = '9780192843133'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 48 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 48 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2021/042' WHERE b.isbn = '9781305585126'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 42 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 42 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/017' WHERE b.isbn = '9780134494166'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 36 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 36 DAY), INTERVAL 14 DAY), NULL, 1
FROM books b JOIN members m ON m.reg_no = 'KU/STAFF/023' WHERE b.isbn = '9780133594140'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/001' WHERE b.isbn = '9781285740621'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 24 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 24 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/002' WHERE b.isbn = '9780137035151'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 18 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 18 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2023/014' WHERE b.isbn = '9780321836960'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 12 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 12 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2022/027' WHERE b.isbn = '9780060833459'
UNION ALL SELECT b.id, m.id, DATE_SUB(CURRENT_DATE(), INTERVAL 6 DAY), DATE_ADD(DATE_SUB(CURRENT_DATE(), INTERVAL 6 DAY), INTERVAL 14 DAY), NULL, 0
FROM books b JOIN members m ON m.reg_no = 'KU/ST/2024/005' WHERE b.isbn = '9780141187761';

COMMIT;

-- ---------------------------------------------------------
-- Verification
-- ---------------------------------------------------------

SELECT 'categories' AS metric, COUNT(*) AS record_count FROM categories
UNION ALL SELECT 'authors', COUNT(*) FROM authors
UNION ALL SELECT 'books', COUNT(*) FROM books
UNION ALL SELECT 'book_authors', COUNT(*) FROM book_authors
UNION ALL SELECT 'members', COUNT(*) FROM members
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'outstanding_loans', COUNT(*) FROM loans WHERE returned_at IS NULL
UNION ALL SELECT 'returned_loans', COUNT(*) FROM loans WHERE returned_at IS NOT NULL;

SELECT COUNT(*) AS books_with_zero_available_copies
FROM (
    SELECT b.id
    FROM books b
    LEFT JOIN loans l
        ON l.book_id = b.id
       AND l.returned_at IS NULL
    GROUP BY b.id, b.total_copies
    HAVING b.total_copies - COUNT(l.id) <= 0
) AS unavailable_books;

SELECT 'books.category_id' AS foreign_key, COUNT(*) AS orphan_count
FROM books b LEFT JOIN categories c ON c.id = b.category_id
WHERE b.category_id IS NOT NULL AND c.id IS NULL
UNION ALL
SELECT 'book_authors.book_id', COUNT(*)
FROM book_authors ba LEFT JOIN books b ON b.id = ba.book_id
WHERE b.id IS NULL
UNION ALL
SELECT 'book_authors.author_id', COUNT(*)
FROM book_authors ba LEFT JOIN authors a ON a.id = ba.author_id
WHERE a.id IS NULL
UNION ALL
SELECT 'loans.book_id', COUNT(*)
FROM loans l LEFT JOIN books b ON b.id = l.book_id
WHERE b.id IS NULL
UNION ALL
SELECT 'loans.member_id', COUNT(*)
FROM loans l LEFT JOIN members m ON m.id = l.member_id
WHERE m.id IS NULL;

CREATE TABLE authors (
    author_id  INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    country    VARCHAR(50)
);

CREATE TABLE books (
    book_id          INT PRIMARY KEY AUTO_INCREMENT,
    author_id        INT NOT NULL,
    title            VARCHAR(150) NOT NULL,
    genre            VARCHAR(50),
    publication_year INT,
    isbn             VARCHAR(20) UNIQUE NOT NULL,
    CONSTRAINT chk_book_year CHECK (publication_year BETWEEN 1000 AND 2100),
    CONSTRAINT fk_books_author
        FOREIGN KEY (author_id) REFERENCES authors(author_id)
        ON DELETE RESTRICT
);

CREATE TABLE members (
    member_id  INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50)  NOT NULL,
    last_name  VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    phone      VARCHAR(25)
);

CREATE TABLE loans (
    loan_id     INT PRIMARY KEY AUTO_INCREMENT,
    member_id   INT NOT NULL,
    book_id     INT NOT NULL,
    loan_date   DATE NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    CONSTRAINT chk_due_date    CHECK (due_date >= loan_date),
    CONSTRAINT chk_return_date CHECK (return_date IS NULL OR return_date >= loan_date),
    CONSTRAINT fk_loans_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_loans_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON DELETE RESTRICT,
    CONSTRAINT uq_member_book_date
        UNIQUE (member_id, book_id, loan_date)
);

INSERT INTO authors (first_name, last_name, country) VALUES
('George', 'Orwell',     'United Kingdom'),
('Agatha', 'Christie',   'United Kingdom'),
('Fyodor', 'Dostoevsky', 'Russia');

INSERT INTO books (author_id, title, genre, publication_year, isbn) VALUES
(1, '1984',                        'Dystopian', 1949, '978-1-000001-01-1'),
(1, 'Animal Farm',                 'Satire',    1945, '978-1-000001-02-8'),
(2, 'Murder on the Orient Express','Mystery',   1934, '978-1-000001-03-5'),
(2, 'And Then There Were None',    'Mystery',   1939, '978-1-000001-04-2'),
(3, 'Crime and Punishment',        'Classic',   1866, '978-1-000001-05-9'),
(3, 'The Brothers Karamazov',      'Classic',   1880, '978-1-000001-06-6');

INSERT INTO members (first_name, last_name, email, phone) VALUES
('Narek',  'Avagyan',    'narek.avagyan@example.com',    '+374-91-111111'),
('Lilit',  'Mkrtchyan',  'lilit.mkrtchyan@example.com',  '+374-93-222222'),
('Davit',  'Stepanyan',  'davit.stepanyan@example.com',  '+374-77-333333'),
('Ani',    'Vardanyan',  'ani.vardanyan@example.com',    '+374-94-444444'),
('Tigran', 'Hovhannisyan','tigran.hovhannisyan@example.com','+374-55-555555');

INSERT INTO loans (member_id, book_id, loan_date, due_date, return_date) VALUES
(1, 1, '2026-11-01', '2026-11-15', '2026-11-12'),
(1, 3, '2026-11-05', '2026-11-19', '2026-11-18'),
(2, 2, '2026-11-08', '2026-11-22', NULL),
(3, 5, '2026-11-10', '2026-11-24', '2026-11-20'),
(4, 1, '2026-11-20', '2026-12-04', NULL),
(5, 4, '2026-11-25', '2026-12-09', NULL),
(2, 6, '2026-12-01', '2026-12-15', NULL),
(3, 1, '2026-12-02', '2026-12-16', NULL);

SELECT * FROM members;

SELECT
    b.book_id,
    b.title,
    b.genre,
    b.publication_year,
    a.first_name AS author_first_name,
    a.last_name  AS author_last_name
FROM books b
JOIN authors a ON b.author_id = a.author_id;

SELECT
    l.loan_id,
    m.first_name,
    m.last_name,
    b.title,
    l.loan_date,
    l.due_date,
    l.return_date
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books b   ON l.book_id   = b.book_id
WHERE m.email = 'narek.avagyan@example.com';

SELECT
    a.first_name AS author_first_name,
    a.last_name  AS author_last_name,
    b.title,
    b.genre,
    b.publication_year
FROM books b
JOIN authors a ON b.author_id = a.author_id
WHERE a.author_id = 1;

SELECT
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS times_borrowed
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC;

SELECT *
FROM books
WHERE publication_year > 1900;

SELECT *
FROM members
ORDER BY last_name ASC;

SELECT
    b.title,
    m.first_name,
    m.last_name,
    l.loan_date,
    l.due_date
FROM loans l
JOIN books b   ON l.book_id   = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NULL;

SELECT
    b.title,
    m.last_name,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b   ON l.book_id   = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NULL
  AND l.due_date < CURDATE();

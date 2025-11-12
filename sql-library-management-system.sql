-- 2. Membuat Tabel: Books (Buku)
CREATE TABLE Books (
    book_id SERIAL PRIMARY KEY, -- SERIAL otomatis menghasilkan nomor unik (Auto-increment)
    title VARCHAR(255) NOT NULL,
    author VARCHAR(100),
    publication_year INT,
    genre VARCHAR(50)
);

-- 3. Membuat Tabel: Members (Anggota)
CREATE TABLE Members (
    member_id SERIAL PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    phone_number VARCHAR(15),
    join_date DATE DEFAULT CURRENT_DATE
);

-- 4. Membuat Tabel: Loans (Peminjaman)
CREATE TABLE Loans (
    loan_id SERIAL PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE, -- NULL jika buku belum dikembalikan
    
    -- Menambahkan Foreign Key untuk menghubungkan ke tabel Books
    FOREIGN KEY (book_id) REFERENCES Books(book_id), 
    
    -- Menambahkan Foreign Key untuk menghubungkan ke tabel Members
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);

INSERT INTO Books (title, author, publication_year, genre) VALUES
('Laskar Pelangi', 'Andrea Hirata', 2005, 'Fiksi'),
('A Study in Scarlet', 'Sir Arthur Conan Doyle', 1887, 'Misteri'),
('Sapiens: A Brief History of Humankind', 'Yuval Noah Harari', 2011, 'Non-Fiksi'),
('Filosofi Kopi', 'Dee Lestari', 2006, 'Fiksi'),
('The Alchemist', 'Paulo Coelho', 1988, 'Fiksi');

-- Cek: Pastikan 5 baris data masuk
SELECT * FROM Books;

-- Memasukkan 3 data anggota fiktif
INSERT INTO Members (member_name, address, phone_number) VALUES
('Risa Saraswati', 'Jl. Merak No. 10, Bandung', '081234567890'),
('Bima Sakti', 'Komplek Surya Indah Blok A, Jakarta', '085511223344'),
('Dewi Lestari', 'Perumahan Damai Sentosa, Surabaya', '087799887766');

-- Cek: Pastikan 3 baris data masuk
SELECT * FROM Members;

-- loan 1: Risa meminjam Laskar Pelangi dan sudah dikembalikan
INSERT INTO Loans (book_id, member_id, loan_date, due_date, return_date) VALUES
(1, 1, '2025-10-01', '2025-10-15', '2025-10-10');

-- loan 2: Bima meminjam Sapiens dan sudah dikembalikan
INSERT INTO Loans (book_id, member_id, loan_date, due_date, return_date) VALUES
(3, 2, '2025-10-05', '2025-10-19', '2025-10-25'); -- Terlambat

-- loan 3: Dewi meminjam The Alchemist (BELUM dikembalikan - return_date IS NULL)
INSERT INTO Loans (book_id, member_id, loan_date, due_date) VALUES
(5, 3, '2025-11-01', '2025-11-15');

-- loan 4: Risa meminjam A Study in Scarlet (BELUM dikembalikan - return_date IS NULL)
INSERT INTO Loans (book_id, member_id, loan_date, due_date) VALUES
(2, 1, '2025-11-05', '2025-11-19');

-- Cek data peminjaman
SELECT * FROM Loans;

-- Kueri 1: Laporan Buku yang Belum Dikembalikan (Peminjaman Aktif)
SELECT
    L.loan_id,
    M.member_name AS Peminjam,
    B.title AS Judul_Buku,
    L.loan_date AS Tanggal_Pinjam,
    L.due_date AS Batas_Pengembalian
FROM
    Loans L
JOIN
    Members M ON L.member_id = M.member_id
JOIN
    Books B ON L.book_id = B.book_id
WHERE
    L.return_date IS NULL -- Kondisi kunci: Buku belum dikembalikan
ORDER BY
    L.loan_date;

-- Kueri 2: Total Buku yang Pernah Dipinjam oleh Setiap Anggota
SELECT
    M.member_name AS Anggota,
    COUNT(L.loan_id) AS Total_Peminjaman
FROM
    Members M
LEFT JOIN -- LEFT JOIN untuk memastikan anggota yang belum pernah pinjam tetap muncul (Total_Peminjaman = 0)
    Loans L ON M.member_id = L.member_id
GROUP BY
    M.member_name
ORDER BY
    Total_Peminjaman DESC;

-- Kueri 3: Mencari Keterlambatan Pengembalian
SELECT
    M.member_name AS Anggota,
    B.title AS Judul_Buku,
    L.due_date AS Batas_Waktu,
    L.return_date AS Tanggal_Kembali,
    (L.return_date - L.due_date) AS Hari_Terlambat
FROM
    Loans L
JOIN
    Members M ON L.member_id = M.member_id
JOIN
    Books B ON L.book_id = B.book_id
WHERE
    L.return_date IS NOT NULL -- Hanya yang sudah dikembalikan
    AND L.return_date > L.due_date; -- Hanya yang tanggal kembalinya melebihi batas waktu

-- Kueri 4: Menemukan Buku yang Terbit Sebelum Tahun 2000
SELECT 
    title,              -- Memilih kolom Judul Buku
    author,             -- Memilih kolom Penulis
    publication_year    -- Memilih kolom Tahun Terbit
FROM 
    Books               -- Menentukan tabel sumber data
WHERE 
    publication_year < 2000; -- Kondisi filter: hanya tampilkan baris yang tahun terbitnya kurang dari 2000
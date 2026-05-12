CREATE DATABASE QuanLySinhVien;
USE QuanLySinhVien;

-- 1. TẠO BẢNG

-- Bảng khóa học
CREATE TABLE Course (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    duration VARCHAR(50),
    status_course ENUM('Hoat dong', 'Khong hoat dong')
);

-- Bảng môn học
CREATE TABLE Subjects (
    subject_id VARCHAR(10) PRIMARY KEY  CHECK (subject_id LIKE 'MH%'),
    subject_name VARCHAR(100) NOT NULL,
    credit INT CHECK (credit > 0),
    status_subject ENUM('Hoat dong', 'Khong hoat dong'),
    course_id INT NULL, -- môn học có thể chưa thuộc khóa học
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

-- Bảng sinh viên
CREATE TABLE Student (
    student_id VARCHAR(10) PRIMARY KEY CHECK (student_id LIKE 'SV%'),
    student_name VARCHAR(100) NOT NULL,
    birth_year INT CHECK (birth_year >= 1990),
    gender ENUM('Nam', 'Nu'),
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(200),
    status_student ENUM('Dang hoc','Bao luu','Dinh chi','Tot nghiep')
);

-- Bảng CCCD
CREATE TABLE CCCD (
    cccd_id INT PRIMARY KEY AUTO_INCREMENT,
    cccd_number VARCHAR(20) UNIQUE NOT NULL,
    issue_date DATE,
    issue_place VARCHAR(100),
    student_id VARCHAR(10) UNIQUE,
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

-- Bảng đăng ký môn học
CREATE TABLE Registration (
    register_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_id VARCHAR(10),
    student_id VARCHAR(10),
    score FLOAT CHECK (score BETWEEN 0 AND 10),
    register_date DATE DEFAULT (CURRENT_DATE),

    FOREIGN KEY (subject_id) REFERENCES Subjects(subject_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

-- 2. THÊM DỮ LIỆU

INSERT INTO Course(course_name, duration, status_course)
VALUES
('Khoa CNTT', '4 nam', 'Hoat dong'),
('Khoa Kinh Te', '4 nam', 'Hoat dong'),
('Khoa Ngoai Ngu', '3 nam', 'Hoat dong'),
('Khoa Du Lich', '3 nam', 'Khong hoat dong'),
('Khoa Xay Dung', '5 nam', 'Hoat dong');

INSERT INTO Subjects
VALUES
('MH01', 'Toan', 2, 'Hoat dong', 1),
('MH02', 'Ly', 3, 'Hoat dong', 1),
('MH03', 'Hoa', 2, 'Khong hoat dong', 2),
('MH04', 'Van', 2, 'Hoat dong', NULL),
('MH05', 'Anh', 3, 'Hoat dong', NULL);

INSERT INTO Student
VALUES
('SV001', 'Nguyen Van A', 2003, 'Nam', '0123456789', 'Ha Noi', 'Dang hoc'),
('SV002', 'Tran Thi B', 2002, 'Nu', '0987654321', 'Hai Phong', 'Bao luu'),
('SV003', 'Le Van C', 2004, 'Nam', '0111111111', 'Da Nang', 'Dang hoc'),
('SV004', 'Pham Thi D', 2001, 'Nu', '0222222222', 'Hue', 'Tot nghiep'),
('SV005', 'Hoang Van E', 2003, 'Nam', '0333333333', 'TP HCM', 'Dang hoc');

INSERT INTO CCCD(cccd_number, issue_date, issue_place, student_id)
VALUES
('001111111111', '2020-01-01', 'Ha Noi', 'SV001'),
('002222222222', '2020-02-02', 'Hai Phong', 'SV002'),
('003333333333', '2020-03-03', 'Da Nang', 'SV003'),
('004444444444', '2020-04-04', 'Hue', 'SV004'),
('005555555555', '2020-05-05', 'TP HCM', 'SV005');

INSERT INTO Registration(subject_id, student_id, score, register_date)
VALUES
('MH01', 'SV001', 8.5, '2025-01-10'),
('MH02', 'SV001', 7.0, '2025-01-11'),
('MH01', 'SV002', 9.0, '2025-01-12'),
('MH03', 'SV003', 6.5, '2025-01-13'),
('MH05', 'SV005', 8.0, '2025-01-14');

-- 3. UPDATE

UPDATE Subjects
SET subject_name = 'Toan cao cap', credit = 3
WHERE subject_id = 'MH01';

-- 4. DELETE

DELETE FROM Subjects
WHERE status_subject = 'Khong hoat dong';
-- Không xóa được nếu môn học đã tồn tại trong bảng Registration vì bị ràng buộc khóa ngoại


-- 5. TRUY VẤN CƠ BẢN

/*
5a. Lấy thông tin sinh viên

Phân tích:
- Bảng sử dụng:
    + Student
- Vì bảng Student chứa:
    + mã sinh viên
    + tên sinh viên
    + số điện thoại
    + địa chỉ

- Không dùng hàm tính toán
- Không cần GROUP BY
- Không có điều kiện lọc nhóm
*/

SELECT student_id, student_name, phone, address
FROM Student;


/*
5b. Lấy môn học chưa thuộc khóa học

Phân tích:
- Bảng sử dụng:
    + Subject
- Vì bảng Subject chứa:
    + mã môn học
    + tên môn học
    + số tín chỉ
    + course_id

- Điều kiện:
    + course_id IS NULL
    => môn học chưa thuộc khóa học

- Không dùng hàm tính toán
- Không cần GROUP BY
*/

SELECT subject_id, subject_name, credit
FROM Subjects
WHERE course_id IS NULL;


/*
5c. Lấy mã khóa học đã có môn học

Phân tích:
- Bảng sử dụng:
    + Subject

- Vì:
    + course_id nằm trong bảng Subject

- Điều kiện:
    + course_id IS NOT NULL
    => chỉ lấy khóa học đã có môn học

- Dùng DISTINCT:
    + tránh trùng mã khóa học

- Không dùng hàm tính toán
- Không cần GROUP BY
*/

SELECT DISTINCT course_id
FROM Subjects
WHERE course_id IS NOT NULL;


/*
========================================
5d. Lấy thông tin đăng ký môn học
========================================

Phân tích:
- Bảng sử dụng:
    + Registration
        chứa:
        * ngày đăng ký
        * điểm

    + Student
        chứa:
        * mã sinh viên
        * tên sinh viên
        * năm sinh

    + Subject
        chứa:
        * tên môn học

    + CCCD
        chứa:
        * số CCCD

- Các phép JOIN:
    + Registration JOIN Student
    + Registration JOIN Subject
    + Student JOIN CCCD

- Không dùng hàm tính toán
- Không cần GROUP BY

- Sắp xếp:
    + ORDER BY birth_year DESC
    => năm sinh giảm dần
*/

SELECT
    s.student_id,
    s.student_name,
    r.register_date,
    sub.subject_name,
    r.score,
    c.cccd_number
FROM Registration r 
				JOIN Student s ON r.student_id = s.student_id
					JOIN Subjects sub ON r.subject_id = sub.subject_id
						JOIN CCCD c ON s.student_id = c.student_id

ORDER BY s.birth_year DESC;


/*
========================================
6. TRUY VẤN NÂNG CAO
========================================
*/


/*
========================================
6a. Tổng số lần đăng ký từng môn học
========================================

Phân tích:
- Bảng sử dụng:
    + Registration
        chứa dữ liệu đăng ký

- Hàm tính toán:
    + COUNT()
    => đếm số lần đăng ký

- GROUP BY:
    + subject_id
    => gom nhóm theo từng môn học

- Không có điều kiện lọc nhóm
*/

SELECT subject_id, COUNT(register_id) AS total_register
FROM Registration
GROUP BY subject_id;


/*
========================================
6b. Thống kê số môn học từng khóa học
========================================

Phân tích:
- Bảng sử dụng:
    + Course
        chứa tên khóa học

    + Subject
        chứa môn học thuộc khóa nào

- Hàm tính toán:
    + COUNT()
    => đếm số môn học

- GROUP BY:
    + course_id
    + course_name

- LEFT JOIN:
    + hiển thị cả khóa học chưa có môn học

- Không có điều kiện lọc nhóm
*/

SELECT c.course_name,COUNT(s.subject_id) AS total_subject
FROM Course c
LEFT JOIN Subjects s ON c.course_id = s.course_id
GROUP BY c.course_id, c.course_name;

/*
========================================
6c. Tính điểm trung bình sinh viên
========================================

Phân tích:
- Bảng sử dụng:
    + Student
        chứa thông tin sinh viên

    + Registration
        chứa điểm môn học

- Hàm tính toán:
    + AVG()
    => tính điểm trung bình

- GROUP BY:
    + student_id
    + student_name

- Không có điều kiện lọc nhóm
*/

SELECT s.student_id, s.student_name, AVG(r.score) AS avg_score
FROM Student s
JOIN Registration r ON s.student_id = r.student_id
GROUP BY s.student_id, s.student_name;

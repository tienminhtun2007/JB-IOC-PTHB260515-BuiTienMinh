CREATE DATABASE FINALTESTDB;
CREATE TABLE STUDENTS(
    MaHV VARCHAR(10) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    NgaySinh DATE
);

CREATE TABLE COURSES(
    MaKH VARCHAR(10) PRIMARY KEY,
    TenKH VARCHAR(100) NOT NULL,
    TheLoai VARCHAR(50),
    HocPhi NUMERIC(12,2) CHECK(HocPhi >= 0),
    SoLuongHV INT DEFAULT 0
);

CREATE TABLE ENROLLMENTS(
    MaDK VARCHAR(10) PRIMARY KEY,
    MaHV VARCHAR(10) NOT NULL REFERENCES STUDENTS(MaHV),
    MaKH VARCHAR(20) NOT NULL REFERENCES  COURSES(MaKH),
    NgayDangKy DATE DEFAULT CURRENT_DATE,
    TrangThai VARCHAR (50)
);

CREATE TABLE PAYMENTS(
    MaTT VARCHAR(10) PRIMARY KEY,
    MaDK VARCHAR(10) NOT NULL REFERENCES ENROLLMENTS(MaDK),
    PhuongThuc VARCHAR(50),
    NgayThanhToan DATE,
    SoTien NUMERIC(12,2) CHECK(SoTien >= 0)
);

INSERT INTO STUDENTS(MAHV, HOTEN, EMAIL, SDT, NGAYSINH)
VALUES ('S001', 'Nguyen Van An', 'an.n@example.com', '0981234567','1999-10-11'),
       ('S002','Tran Thi Binh', 'binh.t@example.com', '0902345678', '1992-01-02'),
       ('S003', 'Le Minh Chau', 'chau.l@example.com', '0913456789','2001-11-02'),
       ('S004', 'Pham Quoc Dat', 'dat.p@example.com', '0984567890', '1998-02-11'),
       ('S005', 'Vo Thanh Em', 'em.v@example.com', '0935678901', '1998-03-02');

INSERT INTO COURSES(MAKH, TENKH, THELOAI, HOCPHI)
VALUES ('C001', 'Python Basic', 'Lap trinh', 1200000),
       ('C002', 'Digital Mkt', 'Marketing', 850000),
       ('C003', 'Data Analysis', 'Phan tich du lieu', 1500000),
       ('C004', 'UI/UX Design', 'Thiet ke', 1000000),
       ('C005', 'Advanced Java', 'Lap trinh', 1800000);

INSERT INTO ENROLLMENTS(MADK, MAHV, MAKH, NGAYDANGKY, TRANGTHAI)
VALUES ('EN001', 'S001', 'C001', '2025-06-01','Dang hoc'),
       ('EN002', 'S002', 'C001', '2025-06-02', 'Hoan thanh'),
       ('EN003', 'S003', 'C001', '2025=06-03', 'Hoan thanh'),
       ('EN004', 'S004', 'C002','2025-06-04','Da Huy'),
       ('EN005', 'S005', 'C003', '2025-06-05', 'Dang hoc');

INSERT INTO PAYMENTS(MATT, MADK, PHUONGTHUC, NGAYTHANHTOAN, SOTIEN)
VALUES ('PA001', 'EN001', 'Credit Card', '2025-06-01', 1200000),
       ('PA002', 'EN002', 'E-Wallet', '2025-06-02', 1200000),
       ('PA003', 'EN003', 'Bank Transfer', '2025-06-04', 1200000),
       ('PA004', 'EN004', 'Credit Card', '2025-06-05', 850000);

UPDATE COURSES
SET HocPhi = HocPhi * 0.8
WHERE TheLoai = 'Lap trinh';

DELETE FROM STUDENTS
WHERE MaHV = 'S001'; --nguyên nhân lỗi: mã HV này đang được tham chiếu ở bảng enrollments, dẫn đến việc nếu xoá thẳng dữ liệu ở bảng học viên thì sẽ báo lỗi

-- thứ tự câu lệnh xoá chuẩn:
-- xoá payments với mã pa001 trước vì nó chứa giao dịch của học viên s001
DELETE FROM PAYMENTS
WHERE MaDK IN (SELECT MaDK FROM ENROLLMENTS
               WHERE MaHV = 'S001');
-- Xoá thông tin đăng ký trong enrollments
DELETE FROM ENROLLMENTS
WHERE MaHV = 'S001';
-- Xoá thông tin học viên trên hệ thống
DELETE FROM STUDENTS
WHERE MaHV = 'S001';

SELECT e.MaDK, s.HoTen, c.TenKH, p.NgayThanhToan, p.SoTien FROM PAYMENTS p
JOIN ENROLLMENTS e on p.MaDK = e.MaDK
JOIN STUDENTS s on e.MaHV = s.MaHV
JOIN COURSES c on e.MaKH = c.MaKH
ORDER BY p.NgayThanhToan DESC;

SELECT MaHV, HoTen, SDT FROM STUDENTS
WHERE SDT LIKE '098%' AND extract(YEAR FROM NgaySinh) = 1998;

SELECT MaKH, TenKH, HocPhi FROM COURSES
ORDER BY MaKH
LIMIT 2 OFFSET 2;

SELECT s.MaHV, s.HoTen, c.TenKH, p.SoTien FROM STUDENTS s
JOIN ENROLLMENTS e on s.MaHV = e.MaHV
JOIN COURSES c on e.MaKH = c.MaKH
LEFT JOIN PAYMENTS p on e.MaDK = p.MaDK
ORDER BY s.MaHV;

SELECT c.MaKH, c.TenKH, COUNT(e.MaDK) AS "Tong Luot Dang Ky", SUM(p.SoTien) AS "Tong Doanh Thu" FROM COURSES c
JOIN ENROLLMENTS e on c.MaKH = e.MaKH
JOIN PAYMENTS p on e.MaDK = p.MaDK
GROUP BY c.MaKH, c.TenKH
HAVING COUNT(e.MaDK) >= 2;

SELECT e.MaDK, s.MaHV, s.HoTen, e.NgayDangKy FROM ENROLLMENTS e
JOIN STUDENTS s on e.MaHV = s.MaHV
LEFT JOIN PAYMENTS p on e.MaDK = p.MaDK
WHERE p.MaDK IS NULL;

SELECT s.MaHV, s.HoTen, s.Email, SUM(p.SoTien) AS "Tong tien thanh toan" FROM STUDENTS s
JOIN ENROLLMENTS e on s.MaHV = e.MaHV
LEFT JOIN PAYMENTS p on p.MaDK = e.MaDK
GROUP BY s.MaHV, s.HoTen, s.Email
HAVING sum(p.SoTien)> 1000000;

CREATE VIEW vw_RecentEnrollments AS
    SELECT s.HoTen, c.TenKH,  e.NgayDangKy, e.TrangThai FROM ENROLLMENTS e
    JOIN STUDENTS s on e.MaHV = s.MaHV
    JOIN COURSES c on e.MaKH = c.MaKH
    WHERE e.NgayDangKy >= '2025-06-01'
    ORDER BY e.NgayDangKy DESC;

CREATE VIEW vw_HighRevenueCourses AS
    SELECT c.TenKH, c.TheLoai, SUM(p.SoTien) AS "TONG DOANH THU"
    FROM COURSES c
    JOIN ENROLLMENTS e on c.MaKH = e.MaKH
    JOIN PAYMENTS p on e.MaDK = p.MaDK
    GROUP BY c.TenKH, c.TheLoai
    HAVING SUM(p.SoTien) >= 1000000;

CREATE OR REPLACE FUNCTION check_payment_date()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE v_ngay_dang_ky DATE;
BEGIN
    SELECT NgayDangKy INTO v_ngay_dang_ky FROM ENROLLMENTS
    WHERE MaDK = new.MaDK;
    IF New.NgayThanhToan < v_ngay_dang_ky THEN
        RAISE EXCEPTION 'Ngay thanh toan bi sai';
    end if;
    RETURN NEW;
end;
$$;

CREATE TRIGGER tg_check_payment_date
BEFORE INSERT OR UPDATE ON PAYMENTS
FOR EACH ROW
EXECUTE FUNCTION check_payment_date();

ALTER TABLE COURSES
ADD COLUMN TongSoHocVien INT;
CREATE OR REPLACE FUNCTION update_student_count()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
begin
    UPDATE COURSES
    SET tongsohocvien = tongsohocvien+ 1
    WHERE MaKH = NEW.MaKH;
    RETURN new;
end;
$$;

CREATE TRIGGER tg_update_student_count
AFTER INSERT ON ENROLLMENTS
FOR EACH ROW
EXECUTE FUNCTION update_student_count();




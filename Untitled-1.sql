-- ============================================
-- Database Schema for Nha Hang Anh Ba
-- Restaurant Management System
-- SQL Server / MySQL Compatible
-- ============================================

-- Create database (uncomment for SQL Server)
CREATE DATABASE NhaHangAnhBa1;
GO
USE NhaHangAnhBa1;
GO

-- Create database (uncomment for MySQL)
-- CREATE DATABASE IF NOT EXISTS NhaHangAnhBa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE NhaHangAnhBa;

-- ============================================
-- Table: NGUOI_DUNG (User)
-- ============================================
CREATE TABLE NGUOI_DUNG
(
    ma_nguoi_dung INT IDENTITY(1,1) PRIMARY KEY,
    -- Use AUTO_INCREMENT for MySQL
    ten_dang_nhap NVARCHAR(50) NOT NULL UNIQUE,
    mat_khau NVARCHAR(100) NOT NULL,
    ho_ten NVARCHAR(100),
    so_dien_thoai NVARCHAR(20),
    email NVARCHAR(100),
    ma_vai_tro INT DEFAULT 0,
    -- 0: Customer, 1: Staff, 2: Admin
    diem_tich_luy INT DEFAULT 0,
    tong_chi_tieu DECIMAL(18, 2) DEFAULT 0,
    ngay_tao DATETIME DEFAULT GETDATE()
    -- Use NOW() for MySQL
);

-- ============================================
-- Table: DANH_MUC (Category)
-- ============================================
CREATE TABLE DANH_MUC
(
    ma_danh_muc INT IDENTITY(1,1) PRIMARY KEY,
    ten_danh_muc NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(500),
    thu_tu_hien_thi INT DEFAULT 0
);

-- ============================================
-- Table: MON_AN (Dish)
-- ============================================
CREATE TABLE MON_AN
(
    ma_mon INT IDENTITY(1,1) PRIMARY KEY,
    ten_mon NVARCHAR(200) NOT NULL,
    mo_ta NVARCHAR(1000),
    gia DECIMAL(18, 2) NOT NULL,
    hinh_anh NVARCHAR(500),
    luot_xem INT DEFAULT 0,
    con_phuc_vu BIT DEFAULT 1,
    -- Use TINYINT(1) for MySQL
    ma_danh_muc INT,
    FOREIGN KEY (ma_danh_muc) REFERENCES DANH_MUC(ma_danh_muc)
);

-- ============================================
-- Table: BAN_AN (Restaurant Table)
-- ============================================
CREATE TABLE BAN_AN
(
    ma_ban INT IDENTITY(1,1) PRIMARY KEY,
    so_ban NVARCHAR(20) NOT NULL,
    suc_chua INT DEFAULT 4,
    ma_khu_vuc INT,
    trang_thai NVARCHAR(50) DEFAULT N'Trống'
    -- Trống, Có khách, Đặt trước
);

-- ============================================
-- Table: DON_HANG (Order)
-- ============================================
CREATE TABLE DON_HANG
(
    ma_don_hang INT IDENTITY(1,1) PRIMARY KEY,
    thoi_gian_tao DATETIME DEFAULT GETDATE(),
    tong_tien_chua_thue DECIMAL(18, 2) DEFAULT 0,
    thue_VAT DECIMAL(18, 2) DEFAULT 0,
    giam_gia DECIMAL(18, 2) DEFAULT 0,
    tong_thanh_toan DECIMAL(18, 2) DEFAULT 0,
    trang_thai NVARCHAR(50) DEFAULT N'Chờ xử lý',
    -- Chờ xử lý, Đang phục vụ, Chờ thanh toán, Đã thanh toán, Đã hủy
    ma_ban INT,
    ma_nguoi_dung INT,
    FOREIGN KEY (ma_ban) REFERENCES BAN_AN(ma_ban),
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG(ma_nguoi_dung)
);

-- ============================================
-- Table: CHI_TIET_DON_HANG (Order Detail)
-- ============================================
CREATE TABLE CHI_TIET_DON_HANG
(
    ma_chi_tiet INT IDENTITY(1,1) PRIMARY KEY,
    so_luong INT NOT NULL DEFAULT 1,
    don_gia DECIMAL(18, 2) NOT NULL,
    ghi_chu NVARCHAR(500),
    ma_don_hang INT NOT NULL,
    ma_mon INT NOT NULL,
    FOREIGN KEY (ma_don_hang) REFERENCES DON_HANG(ma_don_hang),
    FOREIGN KEY (ma_mon) REFERENCES MON_AN(ma_mon)
);

-- ============================================
-- Table: DAT_BAN (Table Reservation)
-- ============================================
CREATE TABLE DAT_BAN
(
    ma_dat_ban INT IDENTITY(1,1) PRIMARY KEY,
    thoi_gian_dat DATETIME NOT NULL,
    so_nguoi INT NOT NULL,
    ghi_chu NVARCHAR(500),
    trang_thai NVARCHAR(50) DEFAULT N'Chờ xác nhận',
    -- Chờ xác nhận, Đã xác nhận, Đã hủy, Hoàn thành
    thoi_gian_tao DATETIME DEFAULT GETDATE(),
    ma_ban INT,
    ma_khach_hang INT,
    FOREIGN KEY (ma_ban) REFERENCES BAN_AN(ma_ban),
    FOREIGN KEY (ma_khach_hang) REFERENCES NGUOI_DUNG(ma_nguoi_dung)
);

ALTER TABLE DAT_BAN
ADD ngay_dat DATE NULL;
ALTER TABLE DAT_BAN
ADD gio_dat NVARCHAR(10) NULL;
GO

ALTER TABLE DAT_BAN
ADD ho_ten NVARCHAR(100) NULL;
GO

ALTER TABLE DAT_BAN
ADD so_dien_thoai NVARCHAR(20) NULL;
GO
-- ============================================
-- Table: THANH_TOAN (Payment)
-- ============================================
CREATE TABLE THANH_TOAN
(
    ma_thanh_toan INT IDENTITY(1,1) PRIMARY KEY,
    so_tien DECIMAL(18, 2) NOT NULL,
    phuong_thuc NVARCHAR(50) DEFAULT N'Tiền mặt',
    -- Tiền mặt, Thẻ, Chuyển khoản
    thoi_gian_thanh_toan DATETIME DEFAULT GETDATE(),
    trang_thai NVARCHAR(50) DEFAULT N'Thành công',
    -- Thành công, Thất bại
    ma_don_hang INT NOT NULL UNIQUE,
    FOREIGN KEY (ma_don_hang) REFERENCES DON_HANG(ma_don_hang)
);

-- ============================================
-- Table: YEU_THICH (Favorite/Like) - Assignment Requirement
-- ============================================
CREATE TABLE YEU_THICH
(
    ma_yeu_thich INT IDENTITY(1,1) PRIMARY KEY,
    ngay_thich DATETIME DEFAULT GETDATE(),
    ma_nguoi_dung INT NOT NULL,
    ma_mon INT NOT NULL,
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG(ma_nguoi_dung),
    FOREIGN KEY (ma_mon) REFERENCES MON_AN(ma_mon),
    UNIQUE(ma_nguoi_dung, ma_mon)
    -- Prevent duplicate likes
);

-- ============================================
-- Table: CHIA_SE (Share) - Assignment Requirement
-- ============================================
CREATE TABLE CHIA_SE
(
    ma_chia_se INT IDENTITY(1,1) PRIMARY KEY,
    email_nguoi_nhan NVARCHAR(500) NOT NULL,
    ngay_chia_se DATETIME DEFAULT GETDATE(),
    ma_nguoi_dung INT NOT NULL,
    ma_mon INT NOT NULL,
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG(ma_nguoi_dung),
    FOREIGN KEY (ma_mon) REFERENCES MON_AN(ma_mon)
);

-- ============================================
-- Indexes for Performance
-- ============================================
CREATE INDEX idx_nguoi_dung_email ON NGUOI_DUNG(email);
CREATE INDEX idx_mon_an_danh_muc ON MON_AN(ma_danh_muc);
CREATE INDEX idx_mon_an_luot_xem ON MON_AN(luot_xem DESC);
CREATE INDEX idx_don_hang_nguoi_dung ON DON_HANG(ma_nguoi_dung);
CREATE INDEX idx_don_hang_trang_thai ON DON_HANG(trang_thai);
CREATE INDEX idx_don_hang_thoi_gian ON DON_HANG(thoi_gian_tao);
CREATE INDEX idx_yeu_thich_mon ON YEU_THICH(ma_mon);
CREATE INDEX idx_chia_se_mon ON CHIA_SE(ma_mon);

-- ============================================
-- Sample Data
-- ============================================

-- Admin user (password: admin123)
INSERT INTO NGUOI_DUNG
    (ten_dang_nhap, mat_khau, ho_ten, email, ma_vai_tro)
VALUES
    (N'admin', N'admin123', N'Administrator', N'admin@nhahanganhba.com', 2);

-- Staff user (password: staff123)
INSERT INTO NGUOI_DUNG
    (ten_dang_nhap, mat_khau, ho_ten, email, ma_vai_tro)
VALUES
    (N'staff', N'staff123', N'Nhân viên', N'staff@nhahanganhba.com', 1);

-- Customer user (password: customer123)
INSERT INTO NGUOI_DUNG
    (ten_dang_nhap, mat_khau, ho_ten, email, ma_vai_tro)
VALUES
    (N'customer', N'customer123', N'Khách hàng', N'customer@example.com', 0);

-- Categories
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Khai vị', N'Các món khai vị', 1);
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Món chính', N'Các món ăn chính', 2);
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Lẩu', N'Các món lẩu', 3);
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Hải sản', N'Các món hải sản tươi sống', 4);
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Đồ uống', N'Nước ngọt, bia, rượu', 5);
INSERT INTO DANH_MUC
    (ten_danh_muc, mo_ta, thu_tu_hien_thi)
VALUES
    (N'Tráng miệng', N'Các món tráng miệng', 6);

-- Sample Dishes
INSERT INTO MON_AN
    (ten_mon, mo_ta, gia, ma_danh_muc, con_phuc_vu, luot_xem)
VALUES
    (N'Gỏi cuốn tôm thịt', N'Gỏi cuốn tươi ngon với tôm và thịt heo', 45000, 1, 1, 150),
    (N'Nem rán', N'Nem rán giòn tan truyền thống', 55000, 1, 1, 120),
    (N'Phở bò đặc biệt', N'Phở bò với đầy đủ topping', 65000, 2, 1, 500),
    (N'Cơm sườn nướng', N'Cơm tấm sườn nướng thơm ngon', 55000, 2, 1, 300),
    (N'Bún chả Hà Nội', N'Bún chả đúng vị Hà Nội', 60000, 2, 1, 250),
    (N'Lẩu thái hải sản', N'Lẩu thái chua cay với hải sản tươi', 350000, 3, 1, 200),
    (N'Lẩu bò nhúng dấm', N'Lẩu bò nhúng dấm truyền thống', 320000, 3, 1, 180),
    (N'Tôm hùm nướng', N'Tôm hùm nướng bơ tỏi', 850000, 4, 1, 80),
    (N'Cua rang muối', N'Cua rang muối ớt', 450000, 4, 1, 120),
    (N'Coca Cola', N'Nước ngọt Coca Cola lon', 20000, 5, 1, 400),
    (N'Bia Sài Gòn', N'Bia Sài Gòn lon 330ml', 25000, 5, 1, 350),
    (N'Chè thái', N'Chè thái đầy đủ topping', 35000, 6, 1, 100),
    (N'Kem dừa', N'Kem dừa tươi mát', 40000, 6, 1, 90);

-- Restaurant Tables
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'A01', 2, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'A02', 2, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'A03', 4, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'A04', 4, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'B01', 6, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'B02', 6, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'B03', 8, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'VIP01', 10, N'Trống');
INSERT INTO BAN_AN
    (so_ban, suc_chua, trang_thai)
VALUES
    (N'VIP02', 12, N'Trống');

-- ============================================
-- Verify Tables
-- ============================================
-- SELECT * FROM NGUOI_DUNG;
-- SELECT * FROM DANH_MUC;
-- SELECT * FROM MON_AN;
-- SELECT * FROM BAN_AN;

PRINT N'Database schema created successfully!';

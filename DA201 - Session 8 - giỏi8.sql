-- Tạo bảng DonHang
create table DonHang(
    ma_don_hang INT,
    ma_khach_hang INT,
    ngay_dat_hang DATE,
    tong_gia_tri DECIMAL(12, 2)
);
-- Chèn dữ liệu mẫu
insert into DonHang (ma_don_hang, ma_khach_hang, ngay_dat_hang, tong_gia_tri) 
values
(1, 101, '2023-01-20', 350000.00),
(2, 102, '2023-02-10', 1250000.00),
(3, 103, '2023-02-15', 180000.00),
(4, 101, '2023-03-05', 450000.00),
(5, 104, '2023-03-22', 850000.00),
(6, 102, '2023-04-11', 980000.00),
(7, 105, '2023-04-18', 250000.00),
(8, 101, '2023-05-25', 220000.00),
(9, 103, '2023-06-01', 320000.00),
(10, 104, '2023-06-30', 1500000.00),
(11, 102, '2023-07-14', 750000.00),
(12, 101, '2023-08-09', 650000.00),
(13, 106, '2023-09-01', 2800000.00),
(14, 103, '2023-09-20', 250000.00),
(15, 102, '2023-10-10', 1150000.00),
(16, 104, '2023-11-05', 450000.00),
(17, 101, '2023-11-28', 150000.00),
(18, 102, '2023-12-15', 2100000.00);
-- Bước 1: Xây dựng Bảng Dữ liệu Phân tích Khách hàng.
-- Viết một truy vấn SQL duy nhất để tổng hợp dữ liệu từ bảng DonHang, nhóm theo từng ma_khach_hang. Bảng kết quả này là nền tảng cho mọi quyết định sau này và phải bao gồm các chỉ số sau:
select
  ma_khach_hang,
  sum(tong_gia_tri) as tong_chi_tieu,
  count(*) as tong_so_don_hang,
  avg(tong_gia_tri) as chi_tieu_trung_binh,
  min(ngay_dat_hang) as ngay_dau_tien,
  max(ngay_dat_hang) as ngay_gan_nhat
from DonHang
group by ma_khach_hang
order by tong_chi_tieu desc;
-- Bước 2: Thiết kế Hệ thống Phân hạng và Lập luận.
/*
Bước 2: HỆ THỐNG PHÂN HẠNG KHÁCH HÀNG (3 HẠNG: Bạc, Vàng, Bạch Kim)
Thiết kế phân hạng (định nghĩa ngưỡng dựa trên phân bố dữ liệu hiện có):
Hạng Bạch Kim
Tiêu chí phân hạng:
• tong_chi_tieu >= 2,500,000 VND
OR
• (tong_chi_tieu >= 2,000,000 VND AND tong_so_don_hang >= 3)
Quyền lợi đặc biệt (tăng dần so với các hạng thấp hơn):
Giảm 15% cho toàn bộ đơn hàng trong tháng tri ân (hoặc coupon tương đương).
Miễn phí vận chuyển tiêu chuẩn mọi đơn (hoặc miễn phí tăng cấp với đơn trên X).
Truy cập ưu tiên vào chương trình khuyến mãi, hàng giới hạn và quà tặng sinh nhật.
Lập luận ngắn:
• Ngưỡng 2,500,000 VND bắt trúng nhóm khách chi tiêu rất lớn (ví dụ: khách có tổng ~2.8M và 6.2M trong dữ liệu).
• Điều kiện bổ trợ (>=2M và >=3 đơn) nhằm lọc những khách có giá trị lặp lại chứ không chỉ 1 đơn lớn.
Hạng Vàng
Tiêu chí phân hạng:
• 1,000,000 VND <= tong_chi_tieu < 2,500,000 VND
OR
• (tong_chi_tieu >= 900,000 VND AND tong_so_don_hang >= 3)
Quyền lợi đặc biệt:
Giảm 10% cho 1-2 đơn hàng trong tháng ưu đãi.
Miễn phí/giảm phí vận chuyển cho đơn trên ngưỡng thấp (ví dụ > 1,000,000 VND).
Ưu tiên tham gia flash sale hoặc mã giảm giá sớm hơn khách thường.
Lập luận ngắn:
• Mục tiêu là giữ và kích hoạt nhóm khách có chi tiêu trung bình-cao (ví dụ: khách có 1.82M ở dữ liệu).
• Ngưỡng thiết lập để không quá rộng (giữ tính chọn lọc) nhưng đủ để bao gồm khách tái mua.
Hạng Bạc
Tiêu chí phân hạng:
• tong_chi_tieu < 1,000,000 VND
• tong_so_don_hang = 1 (khách mới / đơn lẻ) — dù tổng có thể >500k
Quyền lợi đặc biệt:
Coupon chào mừng (ví dụ 5-8% cho lần mua tiếp theo).
Miễn phí vận chuyển cho đơn hàng đầu tiên đạt ngưỡng nhỏ.
Tin nhắn/nội dung khuyến mãi cá nhân hóa để khuyến khích mua lại.
Lập luận ngắn:
• Nhóm này gồm khách chi tiêu thấp hoặc mới — lợi ích nhằm chuyển họ sang Vàng/Bạch Kim thông qua khuyến mãi và kích hoạt mua lại.
Lưu ý tính thực tế / cách áp dụng:
Ngưỡng được chọn dựa trên phân bố dữ liệu mẫu:
• Totals (ví dụ): 6,230,000; 2,800,000; 2,800,000; 1,820,000; 750,000; 250,000.
• Với ngưỡng Bạch Kim >=2.5M ta sẽ chọn top khách thực sự có giá trị (3 khách trong ví dụ).
• Vàng sẽ bắt những khách có chi tiêu ~1.0M–2.5M (ví dụ: 1.82M).
• Bạc bao gồm phần còn lại.
Có thể điều chỉnh các ngưỡng theo:
• Mục tiêu kinh doanh (ví dụ muốn nhiều khách Bạch Kim hơn => hạ ngưỡng),
• Tần suất khuyến mãi, hoặc
• Phân tích RFM bổ sung (Recency, Frequency, Monetary) cho mô hình tinh vi hơn.
*/



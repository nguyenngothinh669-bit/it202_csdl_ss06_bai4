/* 1. ĐỀ XUẤT ĐA GIẢI PHÁP (LUỒNG TƯ DUY):
--------------------------------------------------------------------------------

- HƯỚNG TIẾP CẬN 1 (LỌC TRỄ - BAD PRACTICE):
    SELECT hotel_id
    FROM Bookings
    GROUP BY hotel_id
    HAVING status = 'COMPLETED' 
       AND COUNT(*) >= 50 
       AND AVG(total_price) > 3000000;
    => Cách này ép Database phải gom nhóm tất cả các dòng (bao gồm cả đơn Hủy/Lỗi) 
       vào bộ nhớ tạm trước khi kiểm tra trạng thái.

- HƯỚNG TIẾP CẬN 2 (LỌC SỚM - CLEAN CODE):
    SELECT hotel_id
    FROM Bookings
    WHERE status = 'COMPLETED'  -- Bước lọc ngay tại nguồn
    GROUP BY hotel_id
    HAVING COUNT(*) >= 50 
       AND AVG(total_price) > 3000000;
    => Cách này chỉ đưa các đơn hàng "thành công" vào quá trình gom nhóm, loại bỏ 
       hoàn toàn dữ liệu thừa ngay từ đầu.

2. BẢNG SO SÁNH & ĐÁNH GIÁ (TRADE-OFF):
--------------------------------------------------------------------------------
| Tiêu chí       | Cách 1 (Lọc Trễ với HAVING)      | Cách 2 (Lọc Sớm với WHERE)     |
|----------------|---------------------------------|--------------------------------|
| Hiệu năng (CPU)| Cao (Do phải tính toán cả đơn rác)| Thấp (Chỉ tính toán dữ liệu chuẩn)|
| RAM (Memory)   | Gánh nặng cực lớn (Buffer rác)   | Tiết kiệm (Chỉ chứa dữ liệu cần) |
| Tốc độ         | Chậm (Xử lý hàng triệu dòng thừa)| Nhanh (Dữ liệu đã được tinh gọn)|

- PHÂN TÍCH GÁNH NẶNG MÁY CHỦ:
  Việc sử dụng Cách 1 gây ra "ô nhiễm" bộ nhớ RAM vì Database Engine phải duy trì 
  các nhóm (Groups) chứa cả đơn CANCELLED/ERROR. CPU phải tốn chu kỳ để thực hiện 
  phép COUNT và AVG cho những đơn hàng mà cuối cùng sẽ bị vứt đi. Cách 2 giúp 
  tối ưu hóa Index trên cột 'status', giảm khối lượng công việc cho máy chủ.

3. THỰC THI (CÂU LỆNH SQL TỐI ƯU NHẤT):
--------------------------------------------------------------------------------
*/

-- TRUY VẤN XUẤT DANH SÁCH KHÁCH SẠN ĐẠT CHUẨN VINH DANH:

SELECT 
		hotel_id , 
        COUNT(id) AS total_successful_bookings,
        AVG(total_price) AS average_revenue 
FROM Bookings 
WHERE status = 'COMPLETED' 
GROUP BY hotel_id 
HAVING 
	COUNT(id) >= 50 
    AND AVG(total_price)  > 3000000
ORDER BY average_revenue DESC ; 
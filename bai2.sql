-- Phần A: Phân tích
-- Nguyên lý ACID bị vi phạm:
-- Việc bệnh nhân bị lơ lửng (giường cũ đã mất nhưng giường mới chưa có) vi phạm tính Atomicity. Giao dịch không được thực hiện theo nguyên tắc "tất cả hoặc không có gì", dẫn đến trạng thái dữ liệu không hoàn chỉnh.
-- Phần B: Sửa chữa mã nguồn
-- Chúng ta sẽ sử dụng khối lệnh START TRANSACTION để gom nhóm các câu lệnh và DECLARE EXIT HANDLER để tự động khôi phục dữ liệu nếu có bất kỳ lỗi nào xảy ra trong quá trình chuyển giường.
-- 1. Xóa thủ tục cũ
DROP PROCEDURE IF EXISTS TransferBed;

-- 2. Tạo lại thủ tục mới với cơ chế Transaction bảo mật
DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT, 
    IN p_new_bed_id INT
)
BEGIN
    -- Khai báo trình xử lý lỗi: Nếu gặp lỗi SQL, thực hiện ROLLBACK ngay lập tức
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        -- Có thể bổ sung lệnh SIGNAL ở đây để báo lỗi ra ứng dụng
    END;

    -- Bắt đầu giao dịch thống nhất
    START TRANSACTION;

        -- Thao tác 1: Giải phóng giường cũ của bệnh nhân (Đặt patient_id về NULL)
        UPDATE Beds 
        SET patient_id = NULL 
        WHERE patient_id = p_patient_id;

        -- Thao tác 2: Gán bệnh nhân vào giường mới
        UPDATE Beds 
        SET patient_id = p_patient_id 
        WHERE bed_id = p_new_bed_id;

    -- Nếu cả hai thao tác trên thành công, xác nhận lưu thay đổi
    COMMIT;
    
END //

DELIMITER ;
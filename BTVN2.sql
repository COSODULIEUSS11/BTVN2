
-- =============================================================================
-- PHẦN A: PHÂN TÍCH (ANALYSIS)
-- =============================================================================

/* 
   1. CÂU LỆNH CALL TÁI HIỆN LỖI:
   Giả sử nhân viên gõ nhầm số lượng -500 cho mã vật tư item_id = 10.
*/
CALL AddInventory(10, -500); 

/* 
   2. GIẢI THÍCH LÝ DO LỖI:
   Câu lệnh UPDATE hiện tại thực hiện phép tính: stock_quantity = stock_quantity + p_quantity.
   Về mặt toán học, cộng một số âm tương đương với phép trừ. Vì Procedure không có 
   cơ chế kiểm tra giá trị p_quantity, hệ thống mặc nhiên thực hiện phép tính, 
   khiến tồn kho bị trừ đi thay vì cộng thêm, dẫn đến thất thoát hàng hóa trên dữ liệu.
*/

-- =============================================================================
-- PHẦN B: SỬA CHỮA MÃ NGUỒN (IMPLEMENTATION)
-- =============================================================================

-- 1. Viết lệnh DROP để xóa thủ tục cũ
DROP PROCEDURE IF EXISTS AddInventory;

-- 2. Viết lệnh CREATE tạo lại thủ tục AddInventory mới với cơ chế chặn lỗi
DELIMITER //

CREATE PROCEDURE AddInventory(
    IN p_item_id INT, 
    IN p_quantity INT
)
BEGIN
    -- Kiểm tra quy tắc hệ thống: Số lượng nhập kho phải > 0
    IF p_quantity > 0 THEN
        UPDATE Inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;
    ELSE
        -- Tùy chọn: Có thể phát tín hiệu lỗi để cảnh báo nhân viên
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Số lượng nhập kho bắt buộc phải lớn hơn 0!';
    END IF;
END //

DELIMITER ;

-- =============================================================================
-- ĐÁNH GIÁ (SELF-CHECK)
-- =============================================================================

/*
   - Giải pháp trên đảm bảo chỉ khi dữ liệu truyền vào hợp lệ (> 0) thì mới thực hiện 
     cập nhật kho.
   - Việc sử dụng câu lệnh IF giúp chặn đứng lỗ hổng "số âm", bảo vệ tính toàn vẹn 
     của dữ liệu tồn kho trong mọi trường hợp gõ nhầm của nhân viên.
*/


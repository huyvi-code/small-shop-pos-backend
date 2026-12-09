-- ============================================================================
-- Seed sample categories, products & customers for development/demo
-- Note: Default user accounts will be seeded via DataInitializer using BCrypt
-- ============================================================================

INSERT INTO categories (name, description) VALUES
    ('Đồ uống', 'Nước ngọt, nước suối, trà đóng chai'),
    ('Bánh kẹo', 'Bánh quy, snack, kẹo các loại'),
    ('Nhu yếu phẩm', 'Gia vị, dầu ăn, mì gói, gạo'),
    ('Hóa mỹ phẩm', 'Dầu gội, sữa tắm, nước rửa chén');

INSERT INTO products (sku, barcode, name, category_id, unit, cost_price, sale_price, stock_qty, min_stock_threshold) VALUES
    ('SP001', '8934588012112', 'Nước ngọt Coca-Cola 330ml', 1, 'Lon', 7500, 10000, 50, 10),
    ('SP002', '8934588063053', 'Nước suối Aquafina 500ml', 1, 'Chai', 3500, 5000, 80, 15),
    ('SP003', '8934673101122', 'Trà xanh Không Độ 455ml', 1, 'Chai', 7000, 10000, 4, 10),
    ('SP004', '8936036020014', 'Bánh Snack Oishi Tôm 42g', 2, 'Gói', 4200, 6000, 35, 10),
    ('SP005', '8934563138165', 'Mì Hảo Hảo Tôm Chua Cay 75g', 3, 'Gói', 3400, 4500, 120, 20),
    ('SP006', '8934868151234', 'Dầu ăn Neptune Light 1L', 3, 'Chai', 48000, 56000, 18, 5),
    ('SP007', '8934868112211', 'Nước rửa chén Sunlight Chanh 750g', 4, 'Chai', 26000, 32000, 24, 5);

INSERT INTO customers (full_name, phone, address, notes) VALUES
    ('Khách lẻ tại quầy', NULL, NULL, 'Khách vãng lai mặc định'),
    ('Nguyễn Văn An', '0912345678', 'TP. Thái Nguyên', 'Khách hàng thân thiết'),
    ('Trần Thị Bình', '0987654321', 'TP. Thái Nguyên', NULL);

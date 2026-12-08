-- MISI 1 
CREATE DATABASE db_kopi_lokal;

USE db_kopi_lokal;

CREATE TABLE kategori(
  id_kategori INT PRIMARY KEY AUTO_INCREMENT,
  nama_kategori VARCHAR(50) NOT NULL UNIQUE 
);

CREATE TABLE menu (
  id_menu INT PRIMARY KEY AUTO_INCREMENT,
  id_kategori INT NOT NULL,
  nama_menu VARCHAR(100) NOT NULL,
  harga INT NOT NULL,
  stok INT DEFAULT 0,
  tanggal_rilis DATE,
  CONSTRAINT fk_kategori FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori)
);

CREATE TABLE transaksi (
  id_transaksi INT PRIMARY KEY AUTO_INCREMENT,
  id_menu INT NOT NULL,
  nama_pelanggan VARCHAR(100) NOT NULL,
  jumlah_beli INT NOT NULL,
  tanggal_transaksi DATE,
  CONSTRAINT fk_menu FOREIGN KEY (id_menu) REFERENCES menu(id_menu)
);






-- MISI 2

CREATE INDEX idx_nama_menu
ON menu (nama_menu);

CREATE INDEX idx_tanggal_transaksi
ON transaksi (tanggal_transaksi);

CREATE INDEX idx_menu_tanggal
ON transaksi (id_menu, tanggal_transaksi);

SHOW INDEX FROM transaksi;






-- MISI 3 --

INSERT INTO kategori (nama_kategori) VALUES 
('Kopi'),
('Non-Kopi'), 
('Makanan');

INSERT INTO menu (id_kategori, nama_menu, harga, stok, tanggal_rilis) VALUES 
(1, 'Es Kopi Susu Aren', 22000, 30, '2026-01-01'),
(1, 'Americano', 18000, 25, '2026-01-10'),
(1, 'Caramel Macchiato', 28000, 15, '2026-02-01'),
(2, 'Matcha Latte', 26000, 20, '2026-01-15'),
(2, 'Lemon Tea', 15000, 12, '2026-02-10'),
(3, 'Croissant Butter', 24000, 12, '2026-01-20'),
(3, 'Brownies Cokelat', 20000, 10, '2026-03-01');

INSERT INTO transaksi (id_menu, nama_pelanggan, jumlah_beli, tanggal_transaksi) VALUES 
(1, 'Budi', 4, '2026-02-02'),
(2, 'Siti', 5, '2026-02-05'),
(4, 'Andi', 4, '2026-02-12'),
(1, 'Dewi', 6, '2026-02-18'),
(6, 'Raka', 3, '2026-03-01'),
(5, 'Nadia', 5, '2026-03-03'),
(4, 'Budi', 3, '2026-03-05'),
(6, 'Tono', 2, '2026-03-06'),
(2, 'Salah Input', 1, '2026-03-07');


INSERT INTO transaksi (id_menu, nama_pelanggan, jumlah_beli, tanggal_transaksi) VALUES 
(999, 'Uji FK', 1, '2026-01-01');

-- Server error: `ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`db_kopi_lokal`.`transaksi`, CONSTRAINT `fk_menu` FOREIGN KEY (`id_menu`) REFERENCES `menu` (`id_menu`))' SQL text omitted from user-facing error; enable debug SQL diagnostics to inspect the original statement.

-- Error tersebut terjadi karena kita berusaha memasukan id_menu dengan nilai 999,
-- sementara tabel yang di referensikan (menu) tidak memiliki id tersebut sehingga menimbulkan error.


UPDATE menu
SET harga = 20000
WHERE nama_menu = 'Americano';


DELETE FROM transaksi WHERE id_transaksi = 9;





-- MISI 4

SELECT 
  COUNT(*) AS 'Jumlah menu', 
  MAX(harga) AS 'Harga termahal', 
  MIN(harga) AS 'Harga termurah',
  ROUND(AVG(harga), 0) AS 'Rata-rata harga'
FROM menu;

SELECT 
  SUM(jumlah_beli) AS 'Total penjualan',
  COUNT(*) AS 'Jumlah transaksi'
FROM transaksi;

SELECT 
  *, 
  CONCAT(UPPER(nama_pelanggan),' (', jumlah_beli,') ITEM') 
FROM transaksi WHERE MONTH(tanggal_transaksi) = 2;



-- MISI 5 

SELECT 
  mn.nama_menu, 
  kt.nama_kategori, 
  mn.harga 
FROM kategori kt 
INNER JOIN menu mn
ON kt.id_kategori = mn.id_kategori;

SELECT 
  tr.tanggal_transaksi,
  tr.nama_pelanggan,
  mn.nama_menu,
  kt.nama_kategori,
  tr.jumlah_beli,
  mn.harga,
  tr.jumlah_beli * mn.harga AS subtotal
FROM kategori kt 
INNER JOIN menu mn 
ON kt.id_kategori = mn.id_kategori 
INNER JOIN transaksi tr 
ON tr.id_menu = mn.id_menu;

SELECT 
  *
FROM menu mn 
LEFT JOIN transaksi tr 
ON mn.id_menu = tr.id_menu 
WHERE tr.id_transaksi IS NULL;





-- MISI 6

SELECT 
  mn.id_menu, mn.id_kategori, mn.nama_menu, mn.harga, mn.stok, mn.tanggal_rilis,
  COALESCE(SUM(tr.jumlah_beli), 0) AS total_terjual
FROM menu mn 
LEFT JOIN transaksi tr 
ON mn.id_menu = tr.id_menu
GROUP BY mn.id_menu;

SELECT 
  *
FROM menu mn 
LEFT JOIN transaksi tr 
ON mn.id_menu = tr.id_menu 
WHERE tr.id_transaksi IS NULL;





-- MISI 7

SELECT 
  kt.nama_kategori,
  COUNT(tr.id_transaksi) AS 'Jumlah Transaksi',
  SUM(tr.jumlah_beli) AS 'Total Unit',
  ROUND(AVG(tr.jumlah_beli), 1) AS 'Rata-rata',
  SUM(tr.jumlah_beli * mn.harga) AS 'Total Omzet'
FROM kategori kt 
INNER JOIN menu mn 
ON kt.id_kategori = mn.id_kategori 
INNER JOIN transaksi tr 
ON mn.id_menu = tr.id_menu
GROUP BY kt.id_kategori 
HAVING SUM(tr.jumlah_beli * mn.harga) > 200000;

SELECT 
  mn.nama_menu,
  kt.nama_kategori,
  mn.harga
FROM menu mn
INNER JOIN kategori kt
ON kt.id_kategori = mn.id_kategori
WHERE mn.harga > (
    SELECT AVG(harga)
    FROM menu
);
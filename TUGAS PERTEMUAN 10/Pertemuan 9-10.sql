-- praktik 0 - Validasi Data
SELECT 
    (SELECT COUNT(*) FROM branch) AS total_cabang,
    (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
    (SELECT COUNT(*) FROM lease) AS total_transaksi;


-- praktik 1 - update statistik
analyze branch;
analyze property_for_rent;
analyze lease;

-- praktik 2 - ambil baseline
explain (analyze, buffers, verbose)
select *
from v_rekap_cabang
where city = 'London';

-- praktik 3 - analisis rows
explain (analyze, buffers)
select *
from lease
where property_no = 'P0005';

-- praktik 4 - cek index
select
	tablename,
	indexname,
	indexdef
from
	pg_indexes
where
	schemaname = 'public'
order by
	tablename, indexname;

-- praktik 5 - buat index baru
create index if not exists idx_lease_property_no
on lease(property_no);

analyze lease;

-- praktik 6 - uji lagi setelah index
explain (analyze, buffers)
select *
from lease
where property_no = 'P0005';

-- praktik 7 menguji index gabungan
create index if not exists idx_property_branch_type
on property_for_rent(branch_no, type);

analyze property_for_rent;

explain (analyze, buffers, verbose)
select
	b.branch_no,
	b.city,
	p.type,
	count(l.lease_no) as total_transaksi,
	sum(l.rent_paid) as total_pendapatan
from
	branch b
join
	property_for_rent p
on
	p.branch_no = b.branch_no
join
	lease l
on
	l.property_no = p.property_no
where
	b.city = 'London'
group by
	b.branch_no, b.city, p.type;

-- praktik 8 -standard view vs query view
explain (analyze, buffers, verbose)
select *
from v_rekap_cabang
where city = 'London';

explain (analyze, buffers, verbose)
select
	b.branch_no,
	b.city,
	p.type,
	count(l.lease_no) as total_transaksi,
	sum(l.rent_paid) as total_pendapatan
from
	branch b
join
	property_for_rent p
on
	p.branch_no = b.branch_no
join
	lease l
on
	l.property_no = p.property_no
where
	b.city = 'London'
group by
	b.branch_no, b.city, p.type;

-- praktik 9 - agragasi lebih awal
EXPLAIN (ANALYZE, BUFFERS, VERBOSE) 
SELECT 
b.branch_no, 
b.city, 
p.type, 
SUM(x.total_transaksi) AS total_transaksi, 
SUM(x.total_pendapatan) AS total_pendapatan 
FROM branch b 
JOIN property_for_rent p 
ON p.branch_no = b.branch_no 
JOIN ( 
SELECT 
property_no, 
COUNT(*) AS total_transaksi, 
SUM(rent_paid) AS total_pendapatan 
FROM lease 
GROUP BY property_no 
) x 
ON x.property_no = p.property_no 
WHERE b.city = 'London' 
GROUP BY 
b.branch_no, 
b.city, 
p.type;

-- praktik 10 - materialized view dan refresh
-- Query Benchmark Materialized View 
EXPLAIN (ANALYZE, BUFFERS, VERBOSE) 
SELECT * 
FROM mv_rekap_cabang 
WHERE city = 'London'; 
-- Query Tambah Data Baru 
INSERT INTO lease 
(property_no,payment_method,rent_paid,rent_start,rent_finish) 
VALUES 
('P0005','Transfer',888888, 
CURRENT_DATE, 
CURRENT_DATE + 365); 
-- Query 3 - Standard View 
SELECT * 
FROM v_rekap_cabang 
WHERE city = 'London'; 
-- Query 4 - Materialized View 
SELECT * 
FROM mv_rekap_cabang 
WHERE city = 'London'; 
-- Query 5 - Refresh Materialized View 
REFRESH MATERIALIZED VIEW mv_rekap_cabang; 
-- Query 6 - Verifikasi 
SELECT * 
FROM mv_rekap_cabang 
WHERE city = 'London'; 

-- praktik 11 validasi dan pengukuran berulang
--Query 1 
SELECT * 
FROM v_rekap_cabang 
WHERE city = 'London' 
ORDER BY branch_no, type; 
--Query 2 
SELECT * 
FROM mv_rekap_cabang 
WHERE city = 'London' 
ORDER BY branch_no, type; 
--Query 3 
EXPLAIN (ANALYZE, BUFFERS) 
SELECT * 
FROM v_rekap_cabang 
WHERE city = 'London'; 
--Query 4 
EXPLAIN (ANALYZE, BUFFERS) 
SELECT * 
FROM v_rekap_cabang 
WHERE city = 'London'; 


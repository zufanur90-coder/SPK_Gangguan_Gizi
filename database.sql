-- Hapus tabel lama (aman dijalankan ulang, data lama ikut terhapus)
DROP TABLE IF EXISTS diagnosis_results CASCADE;
DROP TABLE IF EXISTS consultation_symptoms CASCADE;
DROP TABLE IF EXISTS consultations CASCADE;
DROP TABLE IF EXISTS rule_conditions CASCADE;
DROP TABLE IF EXISTS rules CASCADE;
DROP TABLE IF EXISTS symptoms CASCADE;
DROP TABLE IF EXISTS diseases CASCADE;

CREATE TABLE diseases (
    id SERIAL PRIMARY KEY,
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    causes TEXT,
    treatment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE symptoms (
    id SERIAL PRIMARY KEY,
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(20) NOT NULL DEFAULT 'umum',
    fact_key VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rules (
    id SERIAL PRIMARY KEY,
    disease_id INTEGER NOT NULL REFERENCES diseases(id) ON DELETE CASCADE,
    rule_code VARCHAR(10) NOT NULL UNIQUE,
    cf_value DECIMAL(4,2) NOT NULL DEFAULT 0.50,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rule_conditions (
    id SERIAL PRIMARY KEY,
    rule_id INTEGER NOT NULL REFERENCES rules(id) ON DELETE CASCADE,
    symptom_id INTEGER NOT NULL REFERENCES symptoms(id) ON DELETE CASCADE,
    UNIQUE (rule_id, symptom_id)
);

CREATE TABLE consultations (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    trace JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE consultation_symptoms (
    id SERIAL PRIMARY KEY,
    consultation_id INTEGER NOT NULL REFERENCES consultations(id) ON DELETE CASCADE,
    symptom_id INTEGER NOT NULL REFERENCES symptoms(id) ON DELETE CASCADE,
    is_selected BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE diagnosis_results (
    id SERIAL PRIMARY KEY,
    consultation_id INTEGER NOT NULL REFERENCES consultations(id) ON DELETE CASCADE,
    disease_id INTEGER NOT NULL REFERENCES diseases(id) ON DELETE CASCADE,
    confidence_score DECIMAL(4,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO diseases (code, name, description, causes, treatment) VALUES
('P01', 'Sangat Pendek (Severely Stunted)', 'Kondisi tinggi atau panjang badan balita jauh di bawah standar menurut umurnya (Z-score PB/U atau TB/U kurang dari -3 SD). Merupakan bentuk stunting yang berat akibat kekurangan gizi kronis.', 'Kekurangan asupan gizi esensial dalam jangka panjang (protein, zat besi, seng, vitamin A), infeksi berulang, sanitasi buruk, kurangnya akses air bersih, dan kurangnya pengetahuan gizi ibu hamil serta ibu menyusui.', 'Segera periksakan ke puskesmas atau dokter anak untuk penilaian status gizi dan penyebabnya. Penuhi gizi seimbang dengan protein hewani, lengkapi imunisasi, jaga kebersihan dan sanitasi, serta pantau pertumbuhan rutin di posyandu.'),
('P02', 'Pendek (Stunted)', 'Kondisi tinggi atau panjang badan balita di bawah standar menurut umurnya (Z-score PB/U atau TB/U antara -3 SD sampai kurang dari -2 SD).', 'Asupan gizi yang kurang dalam waktu lama, infeksi yang berulang, sanitasi yang buruk, dan pola asuh serta pemberian makan yang kurang tepat.', 'Pantau tinggi dan berat badan rutin di posyandu atau puskesmas. Perbaiki pola makan dengan gizi seimbang termasuk protein hewani, lengkapi imunisasi, dan jaga kebersihan. Konsultasikan dengan tenaga kesehatan bila pertumbuhan tidak mengejar.'),
('P03', 'Gizi Buruk Tanpa Komplikasi', 'Kondisi gizi buruk pada balita yang ditandai berat badan sangat rendah menurut panjang atau tinggi badan (Z-score BB/PB atau BB/TB kurang dari -3 SD) atau edema pada kedua punggung kaki, tanpa disertai tanda komplikasi medis.', 'Asupan energi dan protein yang sangat kurang, pemberian makan yang tidak memadai, serta penyakit infeksi yang berulang.', 'Segera bawa ke puskesmas atau fasilitas kesehatan untuk penanganan gizi buruk, termasuk pemberian makanan terapi sesuai arahan tenaga kesehatan. Jangan memberi makanan dalam jumlah besar sekaligus tanpa arahan. Lakukan pemantauan berat badan secara berkala.'),
('P04', 'Gizi Buruk dengan Komplikasi', 'Kondisi gizi buruk pada balita yang disertai tanda bahaya, seperti edema menyeluruh (anasarka), lingkar lengan atas kurang dari 11,5 cm, atau tanda komplikasi medis (anoreksia, dehidrasi berat, letargi, demam tinggi, pneumonia berat, anemia berat).', 'Gizi buruk yang tidak tertangani disertai infeksi atau gangguan medis lain yang memperberat kondisi anak.', 'Kondisi ini berbahaya dan perlu penanganan segera. Bawa anak ke rumah sakit atau fasilitas kesehatan terdekat untuk perawatan rawat inap. Jangan menunda dan jangan mengobati sendiri.'),
('P05', 'Gizi Kurang', 'Kondisi berat badan balita kurang menurut panjang atau tinggi badan (Z-score BB/PB atau BB/TB antara -3 SD sampai kurang dari -2 SD), atau lingkar lengan atas 11,5 sampai 12,5 cm pada balita usia 6 sampai 59 bulan.', 'Asupan makanan yang belum mencukupi kebutuhan, infeksi berulang, dan pola makan yang kurang bervariasi.', 'Tingkatkan asupan makanan bergizi seimbang dan pemberian makanan tambahan sesuai anjuran tenaga kesehatan. Pantau berat badan setiap bulan di posyandu dan periksakan bila berat badan tidak naik.'),
('P06', 'Gizi Lebih', 'Kondisi berat badan balita berlebih menurut panjang atau tinggi badan (Z-score BB/PB atau BB/TB lebih dari +2 SD sampai +3 SD).', 'Asupan kalori melebihi kebutuhan, kebiasaan makan atau minum manis dan berlemak, kurang aktivitas fisik, serta faktor keturunan.', 'Atur pola makan seimbang, batasi minuman manis dan makanan berminyak, dan ajak anak aktif bergerak. Jangan membatasi makan anak secara ekstrem. Konsultasikan dengan tenaga kesehatan atau ahli gizi.'),
('P07', 'Obesitas', 'Kondisi berat badan balita sangat berlebih menurut panjang atau tinggi badan (Z-score BB/PB atau BB/TB lebih dari +3 SD).', 'Kelebihan asupan kalori yang berlangsung lama, kurang aktivitas fisik, pola makan tinggi gula dan lemak, serta faktor keturunan.', 'Periksakan ke dokter anak atau ahli gizi untuk penilaian dan rencana penanganan yang aman. Perbaiki pola makan, kurangi makanan dan minuman manis, dan tingkatkan aktivitas fisik. Hindari diet ketat tanpa pengawasan tenaga kesehatan.'),
('P08', 'Anemia', 'Kondisi kadar hemoglobin balita rendah (Hb 7 sampai kurang dari 10 g/dL) yang ditandai anak tampak pucat.', 'Asupan zat besi yang kurang, kebutuhan zat besi yang meningkat pada masa pertumbuhan, infeksi berulang, dan kehilangan darah.', 'Berikan makanan kaya zat besi seperti hati, daging, ikan, telur, dan sayuran hijau, disertai sumber vitamin C. Periksakan ke puskesmas atau dokter untuk pemeriksaan darah. Suplemen zat besi hanya diberikan sesuai anjuran tenaga kesehatan.'),
('P09', 'Anemia Berat', 'Kondisi kadar hemoglobin balita sangat rendah (Hb kurang dari 7 g/dL) atau anak tampak sangat pucat.', 'Kekurangan zat besi yang berat dan berkepanjangan, infeksi atau penyakit penyerta, serta kehilangan darah.', 'Segera bawa anak ke fasilitas kesehatan untuk pemeriksaan dan penanganan lanjutan, karena anemia berat dapat memerlukan perawatan di rumah sakit. Jangan memberikan obat tanpa anjuran tenaga kesehatan.');

INSERT INTO symptoms (code, name, category, fact_key) VALUES
('G01', 'Tubuh sangat kurus, tulang tampak menonjol', 'tubuh', 'tubuh_sangat_kurus'),
('G02', 'Tubuh tampak kurus dibanding anak seusianya', 'tubuh', 'tubuh_kurus'),
('G03', 'Tinggi badan jauh lebih pendek dari anak seusianya', 'tubuh', 'tinggi_jauh_lebih_pendek'),
('G04', 'Tinggi badan lebih pendek dari anak seusianya', 'tubuh', 'tinggi_lebih_pendek'),
('G05', 'Kedua punggung kaki bengkak', 'tubuh', 'kaki_bengkak'),
('G06', 'Bengkak di seluruh tubuh', 'tubuh', 'bengkak_seluruh_tubuh'),
('G07', 'Tubuh tampak gemuk, berat badan berlebih', 'tubuh', 'tubuh_gemuk'),
('G08', 'Tubuh sangat gemuk, lipatan lemak tebal', 'tubuh', 'tubuh_sangat_gemuk'),
('G09', 'Lengan atas tampak sangat kecil (kurang dari 11,5 cm bila diukur dengan pita LILA)', 'tubuh', 'lengan_atas_sangat_kecil'),
('G10', 'Berat badan turun atau tidak naik', 'tubuh', 'bb_turun_tidak_naik'),
('G11', 'Wajah dan kelopak mata bagian dalam pucat', 'wajah_mata', 'wajah_mata_pucat'),
('G12', 'Wajah dan kelopak mata bagian dalam sangat pucat', 'wajah_mata', 'wajah_mata_sangat_pucat'),
('G13', 'Telapak tangan dan kaki tampak pucat', 'kulit_rambut', 'telapak_pucat'),
('G14', 'Telapak tangan dan kaki tampak sangat pucat', 'kulit_rambut', 'telapak_sangat_pucat'),
('G15', 'Terlalu lemah untuk menyusu atau makan', 'umum', 'terlalu_lemah_menyusu'),
('G16', 'Ada tanda bahaya (tidak mau makan atau minum, muntah atau diare terus-menerus, sangat lemas dan sulit dibangunkan, demam tinggi, napas cepat atau sesak)', 'umum', 'tanda_bahaya');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R1', 0.90 FROM diseases WHERE code = 'P01';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R1' AND s.code IN ('G03');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R2', 0.80 FROM diseases WHERE code = 'P02';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R2' AND s.code IN ('G04');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R3', 0.80 FROM diseases WHERE code = 'P03';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R3' AND s.code IN ('G01');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R4', 0.80 FROM diseases WHERE code = 'P03';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R4' AND s.code IN ('G05');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R5', 0.95 FROM diseases WHERE code = 'P04';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R5' AND s.code IN ('G01', 'G16');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R6', 0.90 FROM diseases WHERE code = 'P04';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R6' AND s.code IN ('G06');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R7', 0.85 FROM diseases WHERE code = 'P04';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R7' AND s.code IN ('G09');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R8', 0.80 FROM diseases WHERE code = 'P04';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R8' AND s.code IN ('G10', 'G15');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R9', 0.85 FROM diseases WHERE code = 'P05';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R9' AND s.code IN ('G02');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R10', 0.60 FROM diseases WHERE code = 'P05';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R10' AND s.code IN ('G10');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R11', 0.85 FROM diseases WHERE code = 'P06';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R11' AND s.code IN ('G07');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R12', 0.90 FROM diseases WHERE code = 'P07';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R12' AND s.code IN ('G08');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R13', 0.75 FROM diseases WHERE code = 'P08';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R13' AND s.code IN ('G11');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R14', 0.70 FROM diseases WHERE code = 'P08';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R14' AND s.code IN ('G13');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R15', 0.85 FROM diseases WHERE code = 'P09';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R15' AND s.code IN ('G12');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R16', 0.80 FROM diseases WHERE code = 'P09';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R16' AND s.code IN ('G14');

INSERT INTO rules (disease_id, rule_code, cf_value)
SELECT id, 'R17', 0.90 FROM diseases WHERE code = 'P04';

INSERT INTO rule_conditions (rule_id, symptom_id)
SELECT r.id, s.id FROM rules r, symptoms s
WHERE r.rule_code = 'R17' AND s.code IN ('G05', 'G16');

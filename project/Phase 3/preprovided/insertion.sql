-- RDISE course project: Phase III initial synthetic data.
-- File encoding: UTF-8. Contains Persian text; keep this encoding when saving.
-- Run ONCE after schema.sql and BEFORE installing Phase III student objects.
-- This fixed dataset contains 306 rows across 24 tables; it uses no randomness.
-- Original illustrative Phase I records are retained; added records are fictional.
-- Dates are Gregorian. Timestamps are local center clock readings without
-- a time zone and have minute precision, as specified in the handout.
-- For later mutation tests, use times after 2026-11-03 18:00:00.
-- No views, application functions, procedures or triggers are supplied here.

BEGIN;
SET LOCAL search_path TO rdise, public;

-- researcher: 12 rows
INSERT INTO researcher (researcher_id, first_name, last_name, email) VALUES
    ('R01', 'رها', 'شریفی', 'raha.sharifi@center.example'),
    ('R02', 'دارا', 'نادری', 'dara.naderi@center.example'),
    ('R03', 'میلاد', 'امیری', 'milad.amiri@center.example'),
    ('R04', 'نیما', 'کاظمی', 'nima.kazemi@center.example'),
    ('R05', 'نگار', 'مرادی', 'negar.moradi@center.example'),
    ('R06', 'سارا', 'صالحی', 'sara.salehi@center.example'),
    ('R07', 'علی', 'حسینی', 'ali.hosseini@center.example'),
    ('R08', 'مهسا', 'اکبری', 'mahsa.akbari@center.example'),
    ('R09', 'رضا', 'موسوی', 'reza.mousavi@center.example'),
    ('R10', 'آرین', 'رضایی', 'arian.rezaei@center.example'),
    ('R11', 'مریم', 'کریمی', 'maryam.karimi@center.example'),
    ('R12', 'پویا', 'محمدی', 'pouya.mohammadi@center.example');

-- researcher_phone: 9 rows
INSERT INTO researcher_phone (researcher_id, phone_number) VALUES
    ('R01', '09120000101'),
    ('R02', '02144000102'),
    ('R02', '09120000102'),
    ('R04', '09120000104'),
    ('R05', '09120000105'),
    ('R05', '02144000150'),
    ('R07', '02144000150'),
    ('R08', '09120000108'),
    ('R10', '09120000110');

-- team: 4 rows
INSERT INTO team (team_id, name, activity_description) VALUES
    ('T01', 'ادراک ماشین', 'پردازش تصویر و تشخیص مانع'),
    ('T02', 'رباتیک', 'کنترل حرکت و یکپارچه‌سازی ربات'),
    ('T03', 'ابزار دقیق', 'اندازه‌گیری فاصله و توان'),
    ('T04', 'تحلیل داده', 'پایش و بررسی داده‌های حسگر');

-- team_membership: 13 rows
INSERT INTO team_membership (team_id, researcher_id, started_on, role_name) VALUES
    ('T01', 'R01', '2026-10-07', 'مسئول تیم'),
    ('T01', 'R02', '2026-10-07', 'توسعه‌دهنده'),
    ('T01', 'R03', '2026-10-07', 'پژوهشگر'),
    ('T02', 'R02', '2026-10-09', 'تحلیلگر'),
    ('T02', 'R04', '2026-10-07', 'مسئول تیم'),
    ('T02', 'R05', '2026-10-08', 'توسعه‌دهنده'),
    ('T02', 'R06', '2026-10-08', 'پژوهشگر'),
    ('T03', 'R05', '2026-10-10', 'تحلیلگر'),
    ('T03', 'R07', '2026-10-07', 'مسئول تیم'),
    ('T03', 'R08', '2026-10-08', 'توسعه‌دهنده'),
    ('T03', 'R09', '2026-10-08', 'پژوهشگر'),
    ('T04', 'R10', '2026-10-07', 'مسئول تیم'),
    ('T04', 'R11', '2026-10-09', 'پژوهشگر');

-- project: 5 rows
INSERT INTO project (project_id, title, objective, started_on, planned_end_on, team_id, scientific_lead_id) VALUES
    ('P01', 'تشخیص مانع برای سامانهٔ متحرک', 'تشخیص وجود مانع در تصویر و ارزیابی عملکرد', '2026-10-07', NULL, 'T01', 'R01'),
    ('P02', 'ربات حرکت در فضای داخلی', 'ارزیابی تشخیص مسیر و کنترل حرکت', '2026-10-10', '2026-12-20', 'T02', 'R04'),
    ('P03', 'اندازه‌گیری و پایش توان', 'ارزیابی برد و نرم‌افزار ثبت داده', '2026-10-12', '2027-01-10', 'T03', 'R07'),
    ('P04', 'پایش هوشمند حسگرها', 'مقایسهٔ کیفیت تشخیص و دقت اندازه‌گیری', '2026-10-14', NULL, 'T04', 'R10'),
    ('P05', 'بررسی اولیهٔ داده‌های صوتی', 'شناخت داده‌های لازم برای هشدار صوتی', '2026-10-18', NULL, 'T04', 'R11');

-- prototype: 8 rows
INSERT INTO prototype (prototype_id, project_id, name, purpose_description) VALUES
    ('S01', 'P01', 'تشخیص وجود مانع در تصویر', 'دریافت تصویر و اعلام وجود یا نبود مانع'),
    ('S02', 'P01', 'برد اندازه‌گیری فاصله', 'سنجش فاصلهٔ جسم مقابل حسگر'),
    ('S03', 'P02', 'ربات متحرک داخلی', 'حرکت آزمایشی همراه با تشخیص مانع'),
    ('S04', 'P02', 'کنترل‌گر مسیر', 'پردازش مسیر و اعلام فرمان حرکت'),
    ('S05', 'P03', 'برد پایش توان', 'اندازه‌گیری توان مصرفی در آزمون'),
    ('S06', 'P03', 'ثبت‌کنندهٔ دادهٔ حسگر', 'پردازش و ثبت نتیجهٔ خواندن حسگر'),
    ('S07', 'P04', 'واحد پایش ترکیبی', 'تشخیص وضعیت حسگر و ارسال نتیجه'),
    ('S08', 'P04', 'تحلیل‌گر تازه‌معرفی‌شده', 'نمونهٔ بدون نسخه برای پوشش حالت مرزی');

-- software_prototype: 6 rows
INSERT INTO software_prototype (prototype_id, repository_url) VALUES
    ('S01', 'https://git.center.example/obstacle'),
    ('S03', 'https://git.center.example/indoor-robot'),
    ('S04', 'https://git.center.example/path-controller'),
    ('S06', 'https://git.center.example/sensor-logger'),
    ('S07', 'https://git.center.example/smart-monitor'),
    ('S08', 'https://git.center.example/new-analyser');

-- physical_prototype: 4 rows
INSERT INTO physical_prototype (prototype_id, physical_unit_id, unit_description) VALUES
    ('S02', 'UNIT-01', 'برد کنترل و حسگر نصب‌شده روی پایهٔ آزمون'),
    ('S03', 'UNIT-02', 'ربات مشخص با واحد حرکت و حسگر فاصله'),
    ('S05', 'UNIT-03', 'برد مشخص اندازه‌گیری توان'),
    ('S07', 'UNIT-04', 'واحد مشخص پایش همراه برد و حسگر');

-- prototype_version: 13 rows
INSERT INTO prototype_version (prototype_id, version_no, registered_at, registered_by, change_description, package_uri) VALUES
    ('S01', 1, '2026-10-21 08:00', 'R02', 'ثبت نسخهٔ نخست', 'artifacts/S01/v1/'),
    ('S01', 2, '2026-10-23 09:00', 'R02', 'اصلاح تشخیص تصاویر کم‌نور', 'artifacts/S01/v2/'),
    ('S02', 1, '2026-10-23 10:00', 'R02', 'ثبت پیکربندی نخست', 'artifacts/S02/v1/'),
    ('S02', 2, '2026-10-28 09:00', 'R04', 'اصلاح پیکربندی اندازه‌گیری', 'artifacts/S02/v2/'),
    ('S03', 1, '2026-10-23 11:00', 'R04', 'ثبت نسخهٔ اولیهٔ ربات', 'artifacts/S03/v1/'),
    ('S03', 2, '2026-10-28 09:00', 'R04', 'اصلاح نرم‌افزار و پیکربندی', 'artifacts/S03/v2/'),
    ('S03', 3, '2026-11-02 09:00', 'R04', 'نسخهٔ تازه و هنوز آزموده‌نشده', 'artifacts/S03/v3/'),
    ('S04', 1, '2026-10-24 09:00', 'R05', 'ثبت کنترل‌گر اولیه', 'artifacts/S04/v1/'),
    ('S04', 2, '2026-10-28 09:00', 'R05', 'اصلاح کنترل‌گر', 'artifacts/S04/v2/'),
    ('S05', 1, '2026-10-24 09:00', 'R07', 'ثبت برد اولیه', 'artifacts/S05/v1/'),
    ('S06', 1, '2026-10-24 09:00', 'R08', 'ثبت نرم‌افزار اولیه', 'artifacts/S06/v1/'),
    ('S06', 2, '2026-10-28 09:00', 'R08', 'اصلاح ثبت نتایج', 'artifacts/S06/v2/'),
    ('S07', 1, '2026-10-24 09:00', 'R10', 'ثبت نسخهٔ ترکیبی اولیه', 'artifacts/S07/v1/');

-- software_version: 10 rows
INSERT INTO software_version (prototype_id, version_no, primary_language, runtime_or_compiler, operating_system, target_architecture) VALUES
    ('S01', 1, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S01', 2, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S03', 1, 'C++', 'GCC 12', 'Ubuntu 22.04', 'aarch64'),
    ('S03', 2, 'C++', 'GCC 12', 'Ubuntu 22.04', 'aarch64'),
    ('S03', 3, 'C++', 'GCC 12', 'Ubuntu 22.04', 'aarch64'),
    ('S04', 1, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S04', 2, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S06', 1, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S06', 2, 'Python', 'CPython 3.11', 'Ubuntu 22.04', 'x86-64'),
    ('S07', 1, 'C++', 'GCC 12', 'Ubuntu 22.04', 'aarch64');

-- physical_version: 7 rows
INSERT INTO physical_version (prototype_id, version_no, hardware_configuration) VALUES
    ('S02', 1, 'برد کنترل و یک حسگر فاصله؛ حسگر به ورودی برد متصل است.'),
    ('S02', 2, 'پیکربندی ثبت‌شدهٔ S02، نسخهٔ 2؛ برد کنترل و حسگر متناظر.'),
    ('S03', 1, 'پیکربندی ثبت‌شدهٔ S03، نسخهٔ 1؛ برد کنترل و حسگر متناظر.'),
    ('S03', 2, 'پیکربندی ثبت‌شدهٔ S03، نسخهٔ 2؛ برد کنترل و حسگر متناظر.'),
    ('S03', 3, 'پیکربندی ثبت‌شدهٔ S03، نسخهٔ 3؛ برد کنترل و حسگر متناظر.'),
    ('S05', 1, 'پیکربندی ثبت‌شدهٔ S05، نسخهٔ 1؛ برد کنترل و حسگر متناظر.'),
    ('S07', 1, 'پیکربندی ثبت‌شدهٔ S07، نسخهٔ 1؛ برد کنترل و حسگر متناظر.');

-- dataset: 5 rows
INSERT INTO dataset (dataset_id, name, content_type, description, responsible_researcher_id) VALUES
    ('D01', 'تصاویر آزمون مانع', 'تصویر همراه پاسخ مرجع', 'تصاویر دارای برچسب وجود یا نبود مانع', 'R01'),
    ('D02', 'فاصله‌های مرجع', 'رکورد عددی همراه مقدار مرجع', 'فاصله‌های کنترل‌شده برای ارزیابی حسگر', 'R04'),
    ('D03', 'صحنه‌های کم‌نور', 'تصویر همراه پاسخ مرجع', 'صحنه‌های تکمیلی بدون روش مصرف‌کننده در این داده‌ها', 'R06'),
    ('D04', 'دادهٔ صوتی پیشنهادی', 'نمونهٔ صوتی', 'مجموعهٔ معرفی‌شده بدون نسخه', 'R10'),
    ('D05', 'دادهٔ لرزش مرجع', 'دنبالهٔ عددی', 'دادهٔ مستقل برای توسعهٔ آینده', 'R07');

-- dataset_version: 6 rows
INSERT INTO dataset_version (dataset_id, version_no, registered_at, record_count, files_uri) VALUES
    ('D01', 1, '2026-10-20 10:00', 100, 'data/D01/v1/'),
    ('D01', 2, '2026-10-26 12:00', 160, 'data/D01/v2/'),
    ('D02', 1, '2026-10-21 10:00', 40, 'data/D02/v1/'),
    ('D02', 2, '2026-10-28 10:00', 60, 'data/D02/v2/'),
    ('D03', 1, '2026-10-22 10:00', 80, 'data/D03/v1/'),
    ('D05', 1, '2026-10-22 11:00', 50, 'data/D05/v1/');

-- test_method: 7 rows
INSERT INTO test_method (method_id, title, procedure_text, tested_aspect, input_dataset_id, input_dataset_version_no) VALUES
    ('TM01', 'ارزیابی تشخیص مانع و زمان پردازش', 'در هر اجرا، هر یک از ۱۰۰ تصویر D01 نسخهٔ ۱ یک بار پردازش شود. برای M01، تعداد تشخیص‌های مطابق پاسخ مرجع بر تعداد تصاویر تقسیم و حاصل در ۱۰۰ ضرب شود؛ نتیجه با واحد درصد ثبت شود. برای M02، زمان هر تصویر از آماده‌بودن آن در حافظه تا اعلام نتیجه سنجیده شود؛ پیش‌پردازش و تشخیص منظور شوند و راه‌اندازی برنامه و بارگذاری اولیهٔ داده منظور نشوند. مجموع این زمان‌ها بر ۱۰۰ تقسیم و به میلی‌ثانیه ثبت شود.', 'software', 'D01', 1),
    ('TM02', 'بررسی خروج ناخواسته هنگام پردازش مکرر', 'در یک اجرای آزمون، ده نوبت پیاپی انجام شود. هر نوبت با اجرای مجدد برنامه و پردازش D01 نسخهٔ ۱ از تصویر نخست آغاز شود. پردازش کامل همهٔ ۱۰۰ تصویر و پایان عادی، خروج ناخواسته نیست. بسته‌شدن بر اثر خطا پیش از پایان پردازش، یک خروج ناخواسته و پایان همان نوبت است؛ نوبت بعد با آغاز دوبارهٔ برنامه شروع شود. پس از انجام ده نوبت، M03 برابر تعداد نوبت‌های دارای خروج ناخواسته ثبت شود. این ده نوبت، ده رکورد اجرای آزمون نیستند؛ یک اجرا با یک مقدار M03 هستند.', 'software', 'D01', 1),
    ('TM03', 'ارزیابی دقت حسگر فاصله', 'جسمی در فاصلهٔ مرجع ۱۰۰ میلی‌متر قرار گیرد و ده بار فاصله خوانده شود. M04 بیشترین قدرمطلق اختلاف مقدار خوانده‌شده و فاصلهٔ مرجع در این ده خواندن است. در صورت ثبت M05، مدت هر خواندن نیز اندازه‌گیری و اختلاف بیشترین و کمترین مدت به میلی‌ثانیه ثبت شود.', 'physical', NULL, NULL),
    ('TM04', 'ارزیابی سخت‌گیرانهٔ تشخیص در نسخهٔ دادهٔ دوم', 'تمام ۱۶۰ تصویر D01 نسخهٔ ۲ یک بار پردازش شوند. M01 درصد پاسخ‌های مطابق مرجع و M02 میانگین زمان پردازش هر تصویر، با همان تعریف زمانی روش TM01، هستند. در صورت اندازه‌گیری M07، بیشترین حافظهٔ مصرفی برنامه در همین پردازش به مگابایت ثبت شود.', 'software', 'D01', 2),
    ('TM05', 'ارزیابی توان و خطای برد', 'در شرایط ثابت و فاصلهٔ مرجع ۱۰۰ میلی‌متر، ده بار فاصله و توان مصرفی خوانده شوند. M04 بیشترین قدرمطلق خطای فاصله در این ده خواندن، به میلی‌متر است. M06 میانگین حسابی ده مقدار توان، به وات است.', 'physical', NULL, NULL),
    ('TM06', 'ارزیابی پوشش آزمون نرم‌افزار', 'آزمون‌های موجود در بستهٔ نسخه اجرا شوند. M08 از تقسیم تعداد خطوط اجراییِ پوشش‌داده‌شده بر کل خطوط اجرایی برنامه و ضرب حاصل در ۱۰۰ به دست می‌آید؛ معیار، پوشش خط است و پوشش شاخه نیست.', 'software', NULL, NULL),
    ('TM07', 'ارزیابی حسگر با فاصله‌های مرجع', 'برای هر یک از ۴۰ رکوردِ فاصلهٔ مرجع در D02 نسخهٔ ۱، یک بار حسگر خوانده شود. M04 بیشترین قدرمطلق اختلاف مقدار خوانده‌شده و مرجع در کل رکوردها است. در صورت ثبت M05، اختلاف بیشترین و کمترین مدتِ خواندن به میلی‌ثانیه ثبت شود.', 'physical', 'D02', 1);

-- metric: 9 rows
INSERT INTO metric (metric_id, name, unit, numeric_kind, domain_min, domain_max) VALUES
    ('M01', 'درصد تشخیص درست وجود یا نبود مانع', 'درصد', 'decimal', 0, 100),
    ('M02', 'میانگین زمان پردازش هر تصویر تا اعلام نتیجهٔ تشخیص مانع', 'میلی‌ثانیه', 'decimal', 0, NULL),
    ('M03', 'تعداد خروج‌های ناخواستهٔ برنامه', 'بار', 'integer', 0, NULL),
    ('M04', 'بیشینهٔ خطای مطلق اندازه‌گیری فاصله', 'میلی‌متر', 'decimal', 0, NULL),
    ('M05', 'نوسان زمان اندازه‌گیری', 'میلی‌ثانیه', 'decimal', 0, NULL),
    ('M06', 'توان مصرفی', 'وات', 'decimal', 0, NULL),
    ('M07', 'بیشینهٔ حافظهٔ مصرفی برنامه', 'مگابایت', 'decimal', 0, NULL),
    ('M08', 'درصد پوشش خطوط اجرایی نرم‌افزار', 'درصد', 'decimal', 0, 100),
    ('M09', 'دمای محیط', 'درجهٔ سلسیوس', 'decimal', -40, 125);

-- method_metric: 13 rows
INSERT INTO method_metric (method_id, metric_id, is_required, accept_min, accept_max) VALUES
    ('TM01', 'M01', TRUE, 90, NULL),
    ('TM01', 'M02', TRUE, NULL, 100),
    ('TM02', 'M03', TRUE, 0, 0),
    ('TM03', 'M04', TRUE, NULL, 5),
    ('TM03', 'M05', FALSE, NULL, 10),
    ('TM04', 'M01', TRUE, 95, NULL),
    ('TM04', 'M02', TRUE, NULL, 80),
    ('TM04', 'M07', FALSE, NULL, 512),
    ('TM05', 'M04', TRUE, NULL, 3),
    ('TM05', 'M06', TRUE, NULL, 15),
    ('TM06', 'M08', TRUE, 80, NULL),
    ('TM07', 'M04', TRUE, NULL, 2),
    ('TM07', 'M05', FALSE, NULL, 10);

-- version_method: 21 rows
INSERT INTO version_method (prototype_id, version_no, method_id) VALUES
    ('S01', 1, 'TM01'),
    ('S01', 1, 'TM02'),
    ('S01', 2, 'TM01'),
    ('S01', 2, 'TM02'),
    ('S02', 1, 'TM03'),
    ('S02', 2, 'TM03'),
    ('S02', 2, 'TM05'),
    ('S03', 1, 'TM01'),
    ('S03', 1, 'TM03'),
    ('S03', 2, 'TM04'),
    ('S03', 2, 'TM05'),
    ('S04', 1, 'TM01'),
    ('S04', 1, 'TM02'),
    ('S04', 2, 'TM04'),
    ('S04', 2, 'TM06'),
    ('S05', 1, 'TM05'),
    ('S05', 1, 'TM07'),
    ('S06', 1, 'TM01'),
    ('S06', 2, 'TM04'),
    ('S07', 1, 'TM04'),
    ('S07', 1, 'TM07');

-- equipment: 6 rows
INSERT INTO equipment (equipment_id, name, equipment_type, location_text) VALUES
    ('E01', 'رایانهٔ آزمون ۱', 'رایانه', 'فضای آزمون'),
    ('E02', 'پایهٔ آزمون فاصله', 'ابزار اندازه‌گیری', 'فضای آزمون'),
    ('E03', 'توان‌سنج مشترک', 'ابزار اندازه‌گیری', 'تجهیزات و رباتیک'),
    ('E04', 'رایانهٔ کنترل ربات', 'رایانه', 'تجهیزات و رباتیک'),
    ('E05', 'رایانهٔ تحلیل', 'رایانه', 'داده و بررسی گزارش‌ها'),
    ('E06', 'مولد سیگنال آمادهٔ استفاده', 'تجهیز آزمون', 'فضای آزمون');

-- test_run: 30 rows
INSERT INTO test_run (run_id, prototype_id, version_no, method_id, executed_by, started_at, notes) VALUES
    (1000, 'S01', 1, 'TM02', 'R02', '2026-10-22 10:00', NULL),
    (1001, 'S01', 1, 'TM01', 'R02', '2026-10-22 09:00', NULL),
    (1002, 'S01', 2, 'TM01', 'R02', '2026-10-24 09:00', 'پردازش مجموعهٔ کامل تصاویر'),
    (1003, 'S01', 2, 'TM02', 'R02', '2026-10-24 10:00', NULL),
    (1004, 'S01', 2, 'TM01', 'R02', '2026-10-26 09:30', NULL),
    (1005, 'S01', 2, 'TM01', 'R02', '2026-10-26 10:30', 'آزمون پیش از ثبت زمان پردازش لغو شد.'),
    (1006, 'S01', 2, 'TM01', 'R02', '2026-10-26 11:00', NULL),
    (1007, 'S02', 1, 'TM03', 'R04', '2026-10-24 12:00', 'معیار تکمیلی خارج از حد قبولی است؛ معیار الزامی قبول است.'),
    (1008, 'S02', 2, 'TM03', 'R04', '2026-10-29 09:00', NULL),
    (1009, 'S02', 2, 'TM05', 'R07', '2026-10-29 10:00', NULL),
    (1010, 'S03', 1, 'TM01', 'R03', '2026-10-25 09:00', NULL),
    (1011, 'S03', 1, 'TM03', 'R04', '2026-10-25 09:30', NULL),
    (1012, 'S03', 1, 'TM01', 'R05', '2026-10-27 09:00', NULL),
    (1013, 'S03', 2, 'TM04', 'R05', '2026-10-29 09:00', NULL),
    (1014, 'S03', 2, 'TM05', 'R07', '2026-10-29 09:30', NULL),
    (1015, 'S04', 1, 'TM01', 'R05', '2026-10-25 11:00', NULL),
    (1016, 'S04', 1, 'TM02', 'R05', '2026-10-25 11:30', NULL),
    (1017, 'S04', 1, 'TM02', 'R05', '2026-10-27 11:00', NULL),
    (1018, 'S04', 2, 'TM04', 'R05', '2026-10-29 11:00', NULL),
    (1019, 'S05', 1, 'TM05', 'R07', '2026-10-26 12:00', NULL),
    (1020, 'S05', 1, 'TM07', 'R07', '2026-10-26 12:30', NULL),
    (1021, 'S06', 1, 'TM01', 'R08', '2026-10-26 13:00', 'هر دو مقدار دقیقاً روی مرز قبولی‌اند.'),
    (1022, 'S06', 1, 'TM01', 'R08', '2026-10-26 14:00', NULL),
    (1023, 'S06', 2, 'TM04', 'R08', '2026-10-29 13:00', NULL),
    (1024, 'S06', 2, 'TM04', 'R08', '2026-10-29 13:00', 'در تساوی زمان پایان، شناسهٔ بزرگ‌تر انتخاب می‌شود.'),
    (1025, 'S07', 1, 'TM04', 'R10', '2026-10-30 09:00', NULL),
    (1026, 'S07', 1, 'TM07', 'R10', '2026-10-30 09:30', NULL),
    (1027, 'S02', 2, 'TM03', 'R04', '2026-10-30 10:00', NULL),
    (1028, 'S03', 2, 'TM05', 'R07', '2026-10-30 11:00', NULL),
    (1029, 'S05', 1, 'TM07', 'R07', '2026-10-30 12:00', NULL);

-- run_equipment: 32 rows
INSERT INTO run_equipment (run_id, equipment_id) VALUES
    (1000, 'E01'),
    (1001, 'E01'),
    (1002, 'E01'),
    (1003, 'E01'),
    (1004, 'E01'),
    (1005, 'E01'),
    (1007, 'E02'),
    (1008, 'E02'),
    (1009, 'E02'),
    (1009, 'E03'),
    (1010, 'E04'),
    (1011, 'E02'),
    (1011, 'E04'),
    (1012, 'E04'),
    (1013, 'E04'),
    (1014, 'E02'),
    (1014, 'E03'),
    (1016, 'E01'),
    (1017, 'E01'),
    (1018, 'E01'),
    (1019, 'E02'),
    (1019, 'E03'),
    (1020, 'E02'),
    (1021, 'E05'),
    (1022, 'E05'),
    (1023, 'E05'),
    (1024, 'E05'),
    (1025, 'E05'),
    (1026, 'E02'),
    (1027, 'E02'),
    (1028, 'E03'),
    (1029, 'E02');

-- measurement: 48 rows
INSERT INTO measurement (run_id, metric_id, value) VALUES
    (1000, 'M03', 0),
    (1001, 'M01', 88),
    (1001, 'M02', 90),
    (1002, 'M01', 92),
    (1002, 'M02', 75),
    (1003, 'M03', 0),
    (1004, 'M01', 92),
    (1004, 'M02', 115),
    (1005, 'M01', 93),
    (1007, 'M04', 2),
    (1007, 'M05', 12),
    (1008, 'M04', 7),
    (1009, 'M04', 2),
    (1009, 'M06', 12),
    (1010, 'M01', 94),
    (1010, 'M02', 70),
    (1011, 'M04', 3),
    (1012, 'M01', 89),
    (1012, 'M02', 70),
    (1013, 'M01', 97),
    (1013, 'M02', 65),
    (1013, 'M07', 600),
    (1014, 'M04', 2),
    (1014, 'M06', 10),
    (1015, 'M01', 93),
    (1015, 'M02', 80),
    (1016, 'M03', 1),
    (1017, 'M03', 0),
    (1018, 'M01', 98),
    (1018, 'M02', 60),
    (1019, 'M04', 2),
    (1019, 'M06', 14),
    (1020, 'M04', 1.5),
    (1020, 'M05', 5),
    (1021, 'M01', 90),
    (1021, 'M02', 100),
    (1022, 'M01', 89),
    (1022, 'M02', 110),
    (1023, 'M01', 96),
    (1023, 'M02', 79),
    (1024, 'M01', 94),
    (1024, 'M02', 79),
    (1025, 'M01', 99),
    (1025, 'M02', 55),
    (1026, 'M04', 1),
    (1027, 'M04', 4),
    (1028, 'M06', 9),
    (1029, 'M04', 0);
-- Finalize runs only after their measurements have been loaded.
UPDATE test_run SET status = 'completed', ended_at = '2026-10-22 10:30' WHERE run_id = 1000;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-22 09:10' WHERE run_id = 1001;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-24 09:10' WHERE run_id = 1002;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-24 10:30' WHERE run_id = 1003;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-26 09:45' WHERE run_id = 1004;
UPDATE test_run SET status = 'cancelled', ended_at = '2026-10-26 10:35' WHERE run_id = 1005;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-24 12:10' WHERE run_id = 1007;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 09:10' WHERE run_id = 1008;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 10:10' WHERE run_id = 1009;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-25 09:10' WHERE run_id = 1010;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-25 09:40' WHERE run_id = 1011;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-27 09:10' WHERE run_id = 1012;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 09:10' WHERE run_id = 1013;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 09:40' WHERE run_id = 1014;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-25 11:10' WHERE run_id = 1015;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-25 12:00' WHERE run_id = 1016;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-27 11:30' WHERE run_id = 1017;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 11:10' WHERE run_id = 1018;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-26 12:10' WHERE run_id = 1019;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-26 12:40' WHERE run_id = 1020;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-26 13:10' WHERE run_id = 1021;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-26 14:10' WHERE run_id = 1022;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 13:10' WHERE run_id = 1023;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-29 13:10' WHERE run_id = 1024;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-30 09:10' WHERE run_id = 1025;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-30 09:40' WHERE run_id = 1026;
UPDATE test_run SET status = 'completed', ended_at = '2026-10-30 10:10' WHERE run_id = 1027;
UPDATE test_run SET status = 'cancelled', ended_at = '2026-10-30 11:10' WHERE run_id = 1028;

-- issue: 12 rows
INSERT INTO issue (issue_id, prototype_id, version_no, title, description, reported_at, reported_by, related_run_id, status, closed_at, closed_by, closing_note, fixed_version_no) VALUES
    ('I01', 'S01', 2, 'افزایش زمان پردازش تصویر تا نتیجهٔ تشخیص مانع', 'میانگین زمان پردازش هر تصویر تا اعلام وجود یا نبود مانع در اجرای جدید به ۱۱۵ میلی‌ثانیه رسید.', '2026-10-26 10:00', 'R02', 1004, 'open', NULL, NULL, NULL, NULL),
    ('I02', 'S01', 1, 'تشخیص نادرست در تصاویر کم‌نور', 'در اجرای نسخهٔ نخست، درصد تشخیص پایین بود.', '2026-10-22 10:00', 'R02', 1001, 'closed', '2026-10-24 13:00', 'R03', 'با نسخهٔ دوم رفع شد.', 2),
    ('I03', 'S02', 2, 'خطای زیاد حسگر', 'خطای فاصله از حد مجاز قبولی بیشتر شد.', '2026-10-29 10:00', 'R04', 1008, 'open', NULL, NULL, NULL, NULL),
    ('I04', 'S03', 1, 'افت تشخیص ربات', 'در آزمون جدید درصد تشخیص کاهش یافت.', '2026-10-27 10:00', 'R04', 1012, 'closed', '2026-10-29 15:00', 'R06', 'اصلاح در نسخهٔ دوم ثبت شد.', 2),
    ('I05', 'S04', 1, 'ابهام در پیام کنترل‌گر', 'در بررسی مستقل، متن یک پیام کنترلی مبهم بود.', '2026-10-28 09:00', 'R05', NULL, 'open', NULL, NULL, NULL, NULL),
    ('I06', 'S05', 1, 'ابهام در شرح نتیجه', 'نیاز به بررسی شرح نتیجهٔ برد گزارش شد.', '2026-10-26 13:00', 'R07', NULL, 'closed', '2026-10-27 09:00', 'R08', 'پس از بررسی، ایراد نمونه تأیید نشد.', NULL),
    ('I07', 'S06', 1, 'افت کیفیت ثبت داده', 'اجرای جدید شرط‌های قبولی را رعایت نکرد.', '2026-10-26 15:00', 'R08', 1022, 'open', NULL, NULL, NULL, NULL),
    ('I08', 'S06', 2, 'افت تشخیص در اجرای هم‌زمان', 'اجرای دارای شناسهٔ بزرگ‌تر مردود شد.', '2026-10-29 14:00', 'R08', 1024, 'open', NULL, NULL, NULL, NULL),
    ('I09', 'S07', 1, 'بررسی برچسب واحد', 'گزارش مستقل دربارهٔ نوشتهٔ روی واحد فیزیکی ثبت شد.', '2026-10-29 13:00', 'R10', NULL, 'closed', '2026-10-30 10:00', 'R11', 'ایراد پس از بررسی تأیید نشد.', NULL),
    ('I10', 'S03', 2, 'رفتار مشاهده‌شده در بررسی مستقل', 'یک رفتار نیازمند پیگیری خارج از معیارهای عددی گزارش شد.', '2026-10-29 12:00', 'R05', NULL, 'open', NULL, NULL, NULL, NULL),
    ('I11', 'S02', 1, 'بررسی نوشتهٔ روی برد', 'گزارش مستقل دربارهٔ خوانایی نوشتهٔ برد ثبت شد.', '2026-10-25 13:00', 'R07', NULL, 'open', NULL, NULL, NULL, NULL),
    ('I12', 'S04', 1, 'خروج ناخواسته در اجرای نخست', 'یک خروج ناخواسته در ده نوبت مشاهده شد.', '2026-10-25 12:30', 'R05', 1016, 'closed', '2026-10-28 11:00', 'R06', 'اصلاح در نسخهٔ دوم ثبت شد.', 2);

-- review: 9 rows
INSERT INTO review (review_id, prototype_id, version_no, reviewed_by, reviewed_at, decision, explanation) VALUES
    ('RV01', 'S01', 2, 'R03', '2026-10-25 09:00', 'approved', 'نتایج بررسی شدند و بازبین نسخه را تأیید کرد.'),
    ('RV02', 'S03', 1, 'R06', '2026-10-26 09:00', 'approved', 'هر دو جنبه در زمان بررسی قبول بودند.'),
    ('RV03', 'S03', 2, 'R06', '2026-10-29 14:00', 'approved', 'معیار تکمیلی و گزارش باز بررسی شدند؛ نسخه تأیید شد.'),
    ('RV04', 'S04', 1, 'R06', '2026-10-28 13:00', 'needs_revision', 'با وجود قبولی آزمون‌ها، پیام کنترلی نیازمند اصلاح است.'),
    ('RV05', 'S05', 1, 'R09', '2026-10-27 10:00', 'approved', 'نتایج برد پذیرفته شدند.'),
    ('RV06', 'S06', 1, 'R09', '2026-10-26 13:30', 'approved', 'در زمان بازبینی، اجرا روی مرز قبولی پذیرفته شد.'),
    ('RV07', 'S07', 1, 'R11', '2026-10-30 10:00', 'approved', 'هر دو روش انتخاب‌شده قبول‌اند.'),
    ('RV08', 'S02', 2, 'R03', '2026-10-30 10:30', 'approved', 'اجرای جدید حسگر و آزمون توان قبول‌اند.'),
    ('RV09', 'S01', 2, 'R01', '2026-10-25 10:00', 'needs_revision', 'با وجود قبولی معیارها، توضیحات بستهٔ نسخه نیازمند اصلاح است.');

-- review_evidence: 17 rows
INSERT INTO review_evidence (review_id, run_id) VALUES
    ('RV01', 1002),
    ('RV01', 1003),
    ('RV02', 1010),
    ('RV02', 1011),
    ('RV03', 1013),
    ('RV03', 1014),
    ('RV04', 1015),
    ('RV04', 1017),
    ('RV05', 1019),
    ('RV05', 1020),
    ('RV06', 1021),
    ('RV07', 1025),
    ('RV07', 1026),
    ('RV08', 1027),
    ('RV08', 1009),
    ('RV09', 1002),
    ('RV09', 1003);
COMMIT;

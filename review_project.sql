drop database if exists ArmyManagement;
create database ArmyManagement;
use ArmyManagement ;

-- ĐƠN VỊ
create table units (
	unit_id int primary key auto_increment,
    unit_name varchar(100) not null,
    location varchar(50) not null,
    commander_name varchar(50) not null
);

-- QUÂN NHÂN
create table soldiers (
	soldier_id varchar(5) primary key, 
    full_name varchar(50) not null,
    rank_level varchar(50),
    phone_number varchar(15) unique,
    unit_id int,
    foreign key (unit_id) references units(unit_id) on delete cascade,
    birth_date date
);

-- NHIỆM VỤ
create table missions (
	mission_id varchar(5) primary key,
    mission_name varchar(50) not null,
    start_date date,
    budget decimal(18,2),
    status enum('Planned', 'Ongoing', 'Completed')
);

-- PHÂN CÔNG
create table assignments (
	assignment_id int primary key auto_increment,
    soldier_id varchar(5) not null,
    foreign key (soldier_id) references soldiers(soldier_id) on delete cascade,
    mission_id varchar(5) not null,
    foreign key (mission_id) references missions(mission_id) on delete cascade,
    role varchar(50),
    assigned_date date default(current_date())
);

-- NHẬT KÝ HUẤN LUYỆN
create table training_log (
	log_id int primary key auto_increment,
    soldier_id varchar(5),
    foreign key (soldier_id) references soldiers(soldier_id),
    activity_name varchar(50),
    result_score decimal(4,2) check (result_score between 0 and 10) default 5,
    log_date date
);

insert into units (unit_name, location, commander_name)
values
	('Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
	('Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
	('Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
	('Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
	('Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');
    
insert into soldiers
values
	('101', 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
	('102', 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
	('103', 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
	('104', 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
	('105', 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');
    
insert into missions
values
	('501', 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
	('502', 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
	('503', 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
	('504', 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
	('505', 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');
    
insert into assignments (soldier_id, mission_id, role, assigned_date)
values
	(101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
	(102, 501, 'Trinh sát', '2024-01-01'),
	(103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
	(104, 504, 'Pháo thủ', '2024-03-20'),
	(105, 505, 'Tuần tra viên', '2024-02-15');
    
insert into training_log (soldier_id, activity_name, result_score, log_date)
values
	(101, 'Bắn súng AK47', 9.5, '2024-01-10'),
	(101, 'Chạy vũ trang 10km', 8, '2024-01-10'),
	(102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
	(103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
	(104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
	(105, 'Bơi sinh tồn', 7.0, '2024-03-01');
    
-- 1. Tăng budget (ngân sách) thêm 15% cho các nhiệm vụ có trạng thái Ongoing và có ngân sách dưới 500,000,000.
update missions
set budget = budget * 1.15
where status = 'Ongoing' and budget < 500000000;

-- 2. Xóa các nhật ký huấn luyện (training_log) có điểm result_score dưới 3.0 và ghi nhận trước năm 2024.
delete from training_log
where result_score < 3 and log_date < '2024-01-01';

-- 3. Liệt kê full_name, rank_level và unit_id của các quân nhân có cấp bậc là "Thượng úy" hoặc thuộc đơn vị có ID là 1.
select full_name, rank_level, unit_id
from soldiers
where rank_level = "Thượng úy" or unit_id = 1;

-- 4. Liệt kê các nhiệm vụ có ngân sách từ 100tr đến 500tr và tên nhiệm vụ bắt đầu bằng chữ "Chiến dịch".
select * 
from missions
where budget between 100000000 and 500000000 and mission_name like "Chiến dịch%";

-- 5. Hiển thị danh sách quân nhân sắp xếp theo ngày sinh tăng dần, chỉ lấy 3 người ở trang thứ 2 (sử dụng LIMIT, OFFSET).
select * 
from soldiers
order by birth_date asc
limit 3
offset 3;

-- 6. Hiển thị danh sách gồm: Họ tên quân nhân, Tên đơn vị, Tên nhiệm vụ và Vai trò của quân nhân đó trong nhiệm vụ.
select s.full_name, u.unit_name, m.mission_name, a.role
from soldiers as s
join assignments as a
on a.soldier_id = s.soldier_id
join missions as m
on a.mission_id = m.mission_id
join units as u
on u.unit_id = s.unit_id;

-- 7. Thống kê tổng ngân sách các nhiệm vụ Completed theo từng đơn vị (hiển thị Tên đơn vị và Tổng ngân sách), chỉ lấy đơn vị có tổng trên 1 tỷ.
select u.unit_name, sum(budget) as total_budget
from soldiers as s
join assignments as a
on a.soldier_id = s.soldier_id
join missions as m
on a.mission_id = m.mission_id
join units as u
on u.unit_id = s.unit_id
where status = 'Completed'
group by u.unit_name
having total_budget > 1000000000;

-- 8. Tìm quân nhân có điểm trung bình huấn luyện (result_score) cao nhất trong toàn quân.
select s.*, avg(result_score) as avg_score
from soldiers as s
join training_log as tr
on s.soldier_id = tr.soldier_id
group by s.soldier_id
order by avg_score desc
limit 1;

-- 9. Tạo Index trên bảng SOLDIERS cho cột full_name và rank_level để tối ưu tìm kiếm.
create index idx_search_soldiers on soldiers(full_name, rank_level);

-- 10. Tạo một View tên vw_UnitSummary hiển thị: Tên đơn vị, Số lượng quân nhân thuộc đơn vị đó, và Số nhiệm vụ đơn vị đó đang tham gia.

drop view if exists vw_UnitSummary;
create view vw_UnitSummary as
select u.unit_name, count(s.soldier_id) as 'Số lượng quân nhân', count(distinct a.mission_id) as 'Số nhiệm vụ'
from units as u
left join soldiers as s
on u.unit_id = s.unit_id
left join assignments as a
on a.soldier_id = s.soldier_id
group by u.unit_name;

select * from vw_UnitSummary;

select u.unit_name, s.soldier_id, a.mission_id
from units as u
left join soldiers as s
on u.unit_id = s.unit_id
left join assignments as a
on a.soldier_id = s.soldier_id

-- 11. Viết Trigger: Khi một nhiệm vụ được cập nhật sang trạng thái Completed,
--  tự động ghi vào training_log một bản ghi cho tất cả quân nhân tham gia nhiệm vụ đó với nội dung "Mission Accomplished".
drop trigger if exists tg_after_update_missions
delimiter //
create trigger tg_after_update_missions
	after update on missions
    for each row
begin
	if new.status = 'Completed' then
		insert into training_log (activity_name, log_date)
		values
			("Mission Accomplished", now());
	end if;
end;
// delimiter ;

update missions
set status = 'Completed'
where mission_id = 501;

-- 12. Viết Trigger: Khi thêm mới một quân nhân, nếu rank_level để trống, hãy mặc định gán là "Binh nhì".
drop trigger if exists tg_before_insert_soldiers;
delimiter //
create trigger tg_before_insert_soldiers 
	before insert on soldiers
    for each row
begin
	if new.rank_level is null then
		set new.rank_level = "Binh nhì";
	end if;
end;
// delimiter ;

insert into soldiers (soldier_id, full_name, phone_number, unit_id, birth_date)
values
	('106', 'Trần Anh Quốc', '0393130688', 2, '2006-11-02');
    
-- 13. Viết SP nhận vào soldier_id. Nếu quân nhân đó có điểm huấn luyện trung bình > 8.0 thì trả về "Excellent",
--  từ 5.0 - 8.0 trả về "Good", dưới 5.0 trả về "Need Training".
delimiter //
create procedure sp_check_score (
	in p_soldier_id varchar(5),
    out p_notification varchar(20)
)
begin
	declare avg_score decimal(10,2);
    
    select avg(result_score) into avg_score
    from training_log
    where soldier_id = p_soldier_id
    group by soldier_id;
    
    if avg_score > 8 then
		set p_notification = "Excellent";
	elseif avg_score > 5 then
		set p_notification = 'Good';
	else
		set p_notification = "Need Training";
	end if;
end;
// delimiter ;

call sp_check_score ('101', @notification);
select @notification;

-- 14. Viết SP thực hiện việc điều chuyển quân nhân sang đơn vị mới:
	--  1. Bước 1: Cập nhật unit_id mới cho quân nhân.
	--  2. Bước 2: Ghi log vào bảng training_log về việc điều chuyển đơn vị.
	--  3. Sử dụng Transaction để đảm bảo nếu một bước lỗi, toàn bộ quá trình sẽ Rollback
drop procedure if exists sp_change_soldiers;
delimiter //
create procedure sp_change_soldiers (
    in p_soldier_id varchar(5),
	in p_unit_id int
)
begin
	declare exit handler for sqlexception
    begin
        rollback;
    end;

	start transaction;
    
	update soldiers
    set unit_id = p_unit_id
    where soldier_id = p_soldier_id;
    
    insert into training_log (soldier_id, activity_name, log_date)
    values	
		(p_soldier_id, 'Chuyển đơn vị', current_date());
        
	commit;
end;
// delimiter ;

call sp_change_soldiers('102', 1);

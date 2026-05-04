create database football_club_system;
use football_club_system;

-- PHẦN 1: Tạo CSDL và các bảng
create table Teams (
	team_id VARCHAR(5) primary key, -- Mã đội bóng
    team_name VARCHAR(100) unique, -- Tên đội
    stadium VARCHAR(100) not null, -- Sân vận động
    coach VARCHAR(100) not null, -- Huấn luyện viên trưởng
    market_value DECIMAL(15,2) check (market_value > 0), -- Giá trị đội hình (Euro)
    status VARCHAR(20) default ("Active")
);
-- 1. Thêm ràng buộc cho cột market_value: giá trị đội hình phải lớn hơn 0
-- 2. Thiết lập giá trị mặc định cho cột status là 'Active'.

create table Players  (
	player_id VARCHAR(5) primary key, -- Mã cầu thủ
    full_name VARCHAR(100) not null, -- Tên đội
    position VARCHAR(50) not null, -- Vị trí (Tiền đạo, Tiền vệ...)
    nationality VARCHAR(50) not null, -- Quốc tịch
    team_id VARCHAR(5),
    foreign key (team_id) references Teams(team_id), -- FK (refs Teams)
    salary DECIMAL(15,2), -- Lương tuần (Euro)
	birth_year INT
);
-- 3. Thêm cột birth_year (INT) vào bảng Players.

create table Matches (
	match_id INT primary key auto_increment, -- Mã trận đấu
    team_id VARCHAR(5),
    foreign key (team_id) references Teams(team_id), -- FK (refs Teams)
    opponent_name VARCHAR(100) not null, -- Tên đội đối thủ (Ghi trực tiếp)
    match_date DATETIME not null, -- Thời gian diễn ra trận đấu
    ticket_sold INT check (ticket_sold >= 0) -- Số vé đã bán
);

create table Statistics (
	stat_id INT primary key auto_increment, -- Mã số bảng thống kê
    match_id INT,
    foreign key (match_id) references Matches(match_id), -- FK (refs Matches)
    player_id VARCHAR(5),
    foreign key (player_id) references Players(player_id), -- FK (refs Players)
    goals INT not null, -- Số bàn thắng ghi được
    assists INT not null -- Số kiến tạo
);

-- PHẦN 2: Chèn dữ liệu và Thao tác
-- 1. Bảng Teams
insert into Teams (team_id, team_name, stadium, coach, market_value, status)
values
	('T01', 'Manchester City', 'Etihad', 'Pep Guardiola', 1200000000.00, 'Active'), 
	('T02', 'Arsenal', 'Emirates', 'Mikel Arteta', 1100000000.00, 'Active'), 
	('T03', 'Liverpool', 'Anfield', 'Arne Slot', 900000000.00, 'Active'), 
	('T04', 'Manchester United', 'Old Trafford', 'Erik ten Hag', 850000000.00, 'Suspended'), 
	('T05', 'Chelsea', 'Stamford Bridge', 'Enzo Maresca', 950000000.00, 'Active');

-- 2. Bảng Players:
insert into Players (player_id, full_name, position, nationality, team_id, salary, birth_year)
values
	('P01', 'Erling Haaland', 'Tiền đạo', 'Na Uy', 'T01', 400000.00, 2000), 
	('P02', 'Bukayo Saka', 'Tiền vệ', 'Anh', 'T02', 300000.00, 2001), 
	('P03', 'Mohamed Salah', 'Tiền đạo', 'Ai Cập', 'T03', 350000.00, 1992), 
	('P04', 'Bruno Fernandes', 'Tiền vệ', 'Bồ Đào Nha', 'T04', 250000.00, 1994), 
	('P05', 'Cole Palmer', 'Tiền đạo', 'Anh', 'T05', 150000.00, 2002);
    
-- 3. Bảng Matches:
insert into Matches (team_id, opponent_name, match_date, ticket_sold)
values
	('T01', 'Arsenal', '2025-11-10 20:00:00', 55000), 
	('T03', 'Manchester United', '2025-11-12 18:30:00', 60000), 
	('T05', 'Manchester City', '2025-11-15 22:00:00', 40000), 
	('T02', 'Liverpool', '2025-12-01 21:00:00', 60000);

-- 4. Bảng Statistics:
insert into Statistics (match_id, player_id, goals, assists)
values
(1, 'P01', 2, 0),
(1, 'P02', 1, 1), 
(2, 'P03', 1, 0), 
(3, 'P01', 1, 0),
(3, 'P05', 0, 1);

-- YÊU CẦU CẬP NHẬT/XÓA:
-- 1. Cập nhật coach của đội bóng 'T04' thành 'Ruud van Nistelrooy'.
update Teams
set coach = 'Ruud van Nistelrooy'
where team_id = 'T04';

-- 2. Tăng lương tuần (salary) thêm 10% cho tất cả cầu thủ có quốc tịch 'Anh'
update Players
set salary = salary * 1.1
where nationality = 'Anh';

-- 3. Xóa các thống kê (Statistics) của cầu thủ không ghi bàn và không kiến tạo 
-- (goals = 0 và assists = 0).
delete from Statistics
where (goals = 0 and assists = 0);

-- 4. Cập nhật status của các đội bóng có giá trị đội hình 
-- dưới 900,000,000 thành 'Relegated'.
update Teams
set status = 'Relegated'
where market_value < 900000000.00;

-- 5. Cập nhật ticket_sold thành 0 cho các trận đấu diễn ra 
-- trong tháng 11/2025 mà số vé đang để trống (NULL). 
update Matches
set ticket_sold = 0
where (match_date >= '2025-11-01' and match_date <= '2025-11-30') and (ticket_sold is null);

-- PHẦN 3: Truy vấn dữ liệu
-- 1. Liệt kê các cầu thủ có mức lương tuần từ 200,000 đến 400,000 Euro.
select * from Players
where (salary >= 200000.00 and salary <= 400000.00);

-- 2. Lấy full_name, position của cầu thủ có họ 'b'
select full_name from Players
where full_name like 'b%';

-- 3. Hiển thị team_name, stadium, sắp xếp theo market_value giảm dần.
select team_name, stadium from Teams
order by market_value desc;

-- 4. Lấy ra 3 cầu thủ trẻ nhất (dựa trên birth_year).
select * from Players
order by birth_year asc
limit 3;

-- 5. Hiển thị danh sách các trận đấu diễn ra trong tháng 11/2025
select * from Matches
where (match_date >= '2025-11-01' and match_date <= '2025-11-30');

-- 6. Tìm đội bóng có tên bắt đầu bằng 'Man' hoặc kết thúc bằng 'City'.
select * from Teams
where team_name like 'Man%' and team_name like '%City';

-- 7. Lấy thông tin cầu thủ có số bàn thắng trong một trận đấu từ 1 đến 3 bàn.
select * from Players p 
inner join Statistics s on p.player_id = s.player_id
where (goals >= 1 and goals <=3);

-- 8. Sắp xếp danh sách đội bóng theo tên sân vận động (stadium) từ A-Z
select * from Teams
order by team_name asc;

-- NÂNG CAO:
-- 1. Hiển thị match_id, full_name (cầu thủ), goals, match_date của các cầu thủ 
-- thuộc quốc tịch 'Na Uy'.
select m.match_id, p.full_name, s.goals, m.match_date
from Statistics s
inner join Matches m on s.match_id = m. match_id
inner join Players p on s.player_id = p.player_id
where nationality = 'Na Uy';

-- 2. Thống kê mỗi quốc tịch (nationality) hiện có bao nhiêu cầu thủ trong giải đấu.
select nationality, count(nationality) as total
from Players
group by nationality;

-- 3. Liệt kê tên đội bóng và tổng số trận đấu mà họ đã tham gia với tư cách là 
-- đội chủ nhà (hiển thị cả đội chưa đá trận chủ nhà nào).

-- 4. Tìm các cầu thủ chưa từng ghi bàn hoặc kiến tạo trong bất kỳ trận đấu nào.
select Players.* from Players
inner join Statistics on Players.player_id = Statistics.player_id
where goals = 0 and assists = 0;

-- 5. Tính tổng số tiền lương tuần mà mỗi đội bóng phải chi trả 
-- (dựa trên danh sách cầu thủ hiện có). 

-- 6. Hiển thị tên các cầu thủ đã từng ghi bàn trong từ 2 trận đấu khác nhau trở lên.
select Players.full_name from Players
inner join Statistics on Players.player_id = Statistics.player_id
where goals > 0 and (select count(match_id) > 2 from Matches);

-- 7. Tìm cầu thủ có mức lương tuần cao nhất giải đấu.
select * from Players
order by salary desc
limit 1;

-- 8. Liệt kê thông tin các trận đấu có sự tham gia của đội 'Manchester City' 
-- và có số vé bán ra trên 50,000.
select Matches.* from Matches
inner join Teams on Matches.team_id = Teams.team_id
where team_name = 'Manchester City' and ticket_sold >= 50000;
create database test01;
use test01;

create table Vehicles(
	vehicle_id varchar(5) primary key,
	vehicle_name varchar(100) not null,
	vehicle_type enum( 'Sedan', 'SUV', 'Van', 'Hatchback'), 
	daily_rate decimal(10,2) check (daily_rate > 0),
	status enum ('Available', 'Rented', 'Maintenance') default 'Available'
);

create table Clients(
	client_id varchar(5) primary key,
	full_name varchar(100) not null,
	citizen_id varchar(15) unique,
	phone_number varchar(15),
	register_date date default (current_date)
);

create table Rentals(
	rental_id varchar(5) primary key,
	client_id varchar(5),
	vehicle_id varchar(5),
	start_date date,
	expected_return_date date,
	total_amount decimal(10,2),
	status enum('Active', 'Completed', 'Cancelled') default 'Active',
    
    foreign key (client_id) references Clients(client_id),
    foreign key (vehicle_id) references Vehicles(vehicle_id)
);

create table Payments(
	payment_id varchar(5) primary key,
	rental_id varchar(5),
	payment_date date,
	amount decimal(10,2) check( amount > 0),
	method enum( 'Cash', 'Card', 'Transfer'),
    
    foreign key (rental_id) references Rentals(rental_id)
);

create table Maintenance_Logs(
	log_id int primary key auto_increment,
	vehicle_id varchar(5),
	description text,
	maintenance_date date,
	cost decimal(10,2) check (cost >= 0) default 0,
    
    foreign key (vehicle_id) references Vehicles(vehicle_id)
);

insert into Vehicles
values  ('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
		('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
        ('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
        ('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
        ('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

insert into Clients
values 	('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
		('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
        ('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
        ('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
        ('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');
        
insert into Rentals
values  ('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
		('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
        ('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
        ('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
        ('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');
        
insert into Payments
values  ('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
		('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
        ('P003', 'R004', '2024-12-22', 1000000, 'Card'),
        ('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
        ('P005', 'R005', '2026-01-05', 2000000, 'Cash');
        
insert into Maintenance_Logs
values  (1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
		(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
        (3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
        (4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
        (5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);
        
set sql_safe_updates = 0;
update Vehicles
set daily_rate = daily_rate*1.1
where vehicle_type = 'SUV';

delete from Maintenance_Logs
where cost < 500000 and maintenance_date < '2024-01-01';

select *
from Rentals
where start_date > '2025-01-01' and start_date < '2025-03-31';

select full_name, phone_number
from Clients
where full_name like 'Nguyen%' and register_date < '2025-01-01';

select *
from Payments 
order by amount desc
limit 4
offset 2;

select v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
from Vehicles v
left join Rentals r
on v.vehicle_id = r.vehicle_id;

select c.full_name, c.citizen_id
from Clients c
join Rentals r
on c.client_id = r.client_id
where r.total_amount > 20000000 ;

select v.vehicle_type, count(v.vehicle_id) as 'type_vehicle'
from Vehicles v 
join Rentals r
on v.vehicle_id = r.vehicle_id
group by vehicle_type
order by type_vehicle desc 
limit 1;

create index idx_rental_dates on Rentals(start_date, expected_return_date);

create view vw_vehicle_status_summary as
select v.vehicle_name, v.vehicle_type, count(r.vehicle_id) as 'type_vehicle', sum(r.total_amount) as 'sum'
from Vehicles v 
left join Rentals r
on v.vehicle_id = r.vehicle_id
group by r.vehicle_id;


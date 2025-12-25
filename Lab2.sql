use [LocalDataBase]

create table [Groups]
(
	[id] int identity(1,1) primary key,
	[name] varchar(8) not null,
)

create table Readers
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30) not null,
	[group_id] int not null foreign key references Groups([id]),
	[debt] int null, 
)

create table Publishers
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(20) not null,
)

create table Authors
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30),
)

create table Books
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30) not null,
	[theme] nvarchar(20) not null,
	[price] decimal(2,2) not null,
	[amount] int constraint DF_Books_Amount default 0,
	[publisher_id] int not null foreign key references Publishers([id]),
)

create table Issuance
(
	[reader_id] int not null foreign key references Readers([id]),
	[book_id] int not null foreign key references Books([id]),
	[return_date] datetime not null,
	[actual_return_date] datetime null,
	[issuance_date] datetime not null,
	[books_amount] int not null,
	primary key ([reader_id], [book_id])
)

create table BookAuthor
(
	[book_id] int not null foreign key references Books([id]),
	[author_id] int not null foreign key references Authors
	primary key ([book_id], [author_id])
)

insert into Groups([name])
values
('ПМИ-11БО'),
('ПМИ-12БО'),
('ПМИ-13БО'),
('ПМИ-21БО'),
('ПМИ-22БО'),
('ПМИ-23БО'),
('ПМИ-31БО'),
('ПМИ-32БО'),
('ПМИ-33БО'),
('ПМИ-41БО')

alter table Groups with nocheck add constraint AK_Name unique([name])

alter table Books alter column price decimal(10,2)

exec sp_rename 'Issuance.actural_return_date', 'actual_return_date', 'COLUMN'

alter table Issuance alter column [return_date] date
alter table Issuance alter column [actual_return_date] date
alter table Issuance alter column [issuance_date] date

insert into Publishers ([name])
values
('Эксмо'),
('АСТ'),
('Питер'),
('Дрофа'),
('Мир'),
('Наука'),
('Росмэн'),
('Просвещение'),
('Бином'),
('Техносфера')

insert into Authors ([name])
values
('Толстой Лев Николаевич'),
('Достоевский Федор Михайлович'),
('Пушкин Александр Сергеевич'),
('Тургенев Иван Сергеевич'),
('Гоголь Николай Васильевич'),
('Чехов Антон Павлович'),
('Булгаков Михаил Афанасьевич'),
('Орлов Владимир Викторович'),
('Кинг Стивен'),
('Роулинг Джоан');

insert into Books ([name], [theme], [price], [amount], [publisher_id])
values
('Война и мир', 'Роман', 500.00, 10, 1),
('Преступление и наказание', 'Роман', 300.50, 5, 2),
('Евгений Онегин', 'Поэма', 250.00, 8, 3),
('Отцы и дети', 'Роман', 350.00, 7, 4),
('Мертвые души', 'Поэма', 400.00, 6, 5),
('Вишневый сад', 'Пьеса', 200.00, 9, 6),
('Мастер и Маргарита', 'Роман', 450.00, 10, 7),
('История России', 'История', 550.00, 4, 8),
('Оно', 'Ужасы', 380.00, 3, 9),
('Гарри Поттер', 'Фэнтези', 600.00, 15, 10);

insert into Readers ([name], [group_id])
values
('Иванов Иван', 1),
('Петров Петр', 2),
('Сидоров Сидор', 3),
('Кузнецова Мария', 4),
('Соколова Ольга', 5),
('Новиков Алексей', 6),
('Морозов Дмитрий', 7),
('Волкова Екатерина', 8),
('Алексеев Андрей', 9),
('Лебедева Наталья', 10);

insert into Issuance ([reader_id], [book_id], [return_date], [actual_return_date], [issuance_date], [books_amount])
values
(1, 2, '2023-01-20', '2023-01-18', '2023-01-06', 1),
(2, 2, '2023-02-15', '2023-02-16', '2023-02-01', 1),
(3, 3, '2023-03-10', NULL, '2023-02-24', 1),
(4, 4, '2023-04-05', '2023-04-05', '2023-03-22', 1),
(5, 5, '2023-05-01', '2023-04-29', '2023-04-17', 1),
(6, 6, '2023-06-12', NULL, '2023-05-29', 1),
(7, 7, '2023-07-08', '2023-07-08', '2023-06-24', 1),
(8, 8, '2023-08-03', '2023-08-04', '2023-07-20', 1),
(9, 9, '2023-09-25', NULL, '2023-09-11', 1),
(10, 10, '2023-10-20', '2023-10-19', '2023-10-06', 1);

insert into BookAuthor ([book_id], [author_id])
values
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10);

select * from Books
select * from Readers
select * from Groups
select * from Issuance
select * from Publishers


create table [GroupsG]
(
	[id] int identity(1,1) primary key,
	[name] varchar(8) not null,
) as node

-- + edge таблица между groupsg и readersg
create table ReadersG
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30) not null,
	[debt] int null, 
) as node

create table StudyingIn as edge


create table AuthorsG
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30),
) as node

create table PublishersG
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(20) not null,
) as node

-- + edge таблица между booksg и publishersg, booksg и authorsg
create table BooksG
(
	[id] int identity(1,1) primary key,
	[name] nvarchar(30) not null,
	[theme] nvarchar(20) not null,
	[price] decimal(10,2) not null,
	[amount] int constraint DF_Books_AmountG default 0,
) as node

create table WrittenBy as edge
create table PublishedBy as edge

-- + edge таблица между booksg и IssuanceG, ReadersG и IssuanceG
create table IssuanceG
(
	[id] int identity(1,1) primary key,
	[return_date] datetime not null,
	[actual_return_date] datetime null,
	[issuance_date] datetime not null,
	[books_amount] int not null,
) as node

create table IssuedBy as edge
create table [Contains] as edge

-- Вставка в таблицы нод
insert into GroupsG([name])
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

insert into PublishersG([name])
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

insert into AuthorsG([name])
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
('Роулинг Джоан')

insert into BooksG([name], [theme], [price], [amount])
values
('Война и мир', 'Роман', 500.00, 10),
('Преступление и наказание', 'Роман', 300.50, 5),
('Евгений Онегин', 'Поэма', 250.00, 8),
('Отцы и дети', 'Роман', 350.00, 7),
('Мертвые души', 'Поэма', 400.00, 6),
('Вишневый сад', 'Пьеса', 200.00, 9),
('Мастер и Маргарита', 'Роман', 450.00, 10),
('История России', 'История', 550.00, 4),
('Оно', 'Ужасы', 380.00, 3),
('Гарри Поттер', 'Фэнтези', 600.00, 15)

insert into ReadersG([name])
values
('Иванов Иван'),
('Петров Петр'),
('Сидоров Сидор'),
('Кузнецова Мария'),
('Соколова Ольга'),
('Новиков Алексей'),
('Морозов Дмитрий'),
('Волкова Екатерина'),
('Алексеев Андрей'),
('Лебедева Наталья')

insert into IssuanceG([return_date], [actual_return_date], [issuance_date], [books_amount])
values
('2023-01-20', '2023-01-18', '2023-01-06', 1),
('2023-02-15', '2023-02-16', '2023-02-01', 1),
('2023-03-10', NULL, '2023-02-24', 1),
('2023-04-05', '2023-04-05', '2023-03-22', 1),
('2023-05-01', '2023-04-29', '2023-04-17', 1),
('2023-06-12', NULL, '2023-05-29', 1),
('2023-07-08', '2023-07-08', '2023-06-24', 1),
('2023-08-03', '2023-08-04', '2023-07-20', 1),
('2023-09-25', NULL, '2023-09-11', 1),
('2023-10-20', '2023-10-19', '2023-10-06', 1)

select * from PublishersG
select * from AuthorsG
select * from BooksG
select * from ReadersG
select * from GroupsG

-- Вставка в таблицы ребер
insert into StudyingIn
values
((select $node_id from ReadersG where id = 1),(select $node_id from GroupsG where id = 1)),
((select $node_id from ReadersG where id = 2),(select $node_id from GroupsG where id = 2)),
((select $node_id from ReadersG where id = 3),(select $node_id from GroupsG where id = 3)),
((select $node_id from ReadersG where id = 4),(select $node_id from GroupsG where id = 4)),
((select $node_id from ReadersG where id = 5),(select $node_id from GroupsG where id = 5)),
((select $node_id from ReadersG where id = 6),(select $node_id from GroupsG where id = 6)),
((select $node_id from ReadersG where id = 7),(select $node_id from GroupsG where id = 7)),
((select $node_id from ReadersG where id = 8),(select $node_id from GroupsG where id = 8)),
((select $node_id from ReadersG where id = 9),(select $node_id from GroupsG where id = 9)),
((select $node_id from ReadersG where id = 10),(select $node_id from GroupsG where id = 10))

insert into WrittenBy
values
((select $node_id from BooksG where id = 2),(select $node_id from AuthorsG where id = 1)),
((select $node_id from BooksG where id = 3),(select $node_id from AuthorsG where id = 2)),
((select $node_id from BooksG where id = 4),(select $node_id from AuthorsG where id = 3)),
((select $node_id from BooksG where id = 5),(select $node_id from AuthorsG where id = 4)),
((select $node_id from BooksG where id = 6),(select $node_id from AuthorsG where id = 5)),
((select $node_id from BooksG where id = 7),(select $node_id from AuthorsG where id = 6)),
((select $node_id from BooksG where id = 8),(select $node_id from AuthorsG where id = 7)),
((select $node_id from BooksG where id = 9),(select $node_id from AuthorsG where id = 8)),
((select $node_id from BooksG where id = 10),(select $node_id from AuthorsG where id = 9)),
((select $node_id from BooksG where id = 11),(select $node_id from AuthorsG where id = 10))

insert into PublishedBy
values
((select $node_id from BooksG where id = 2),(select $node_id from PublishersG where id = 1)),
((select $node_id from BooksG where id = 3),(select $node_id from PublishersG where id = 2)),
((select $node_id from BooksG where id = 4),(select $node_id from PublishersG where id = 3)),
((select $node_id from BooksG where id = 5),(select $node_id from PublishersG where id = 4)),
((select $node_id from BooksG where id = 6),(select $node_id from PublishersG where id = 5)),
((select $node_id from BooksG where id = 7),(select $node_id from PublishersG where id = 6)),
((select $node_id from BooksG where id = 8),(select $node_id from PublishersG where id = 7)),
((select $node_id from BooksG where id = 9),(select $node_id from PublishersG where id = 8)),
((select $node_id from BooksG where id = 10),(select $node_id from PublishersG where id = 9)),
((select $node_id from BooksG where id = 11),(select $node_id from PublishersG where id = 10))

insert into IssuedBy
values
((select $node_id from IssuanceG where id = 2),(select $node_id from ReadersG where id = 1)),
((select $node_id from IssuanceG where id = 3),(select $node_id from ReadersG where id = 2)),
((select $node_id from IssuanceG where id = 4),(select $node_id from ReadersG where id = 3)),
((select $node_id from IssuanceG where id = 5),(select $node_id from ReadersG where id = 4)),
((select $node_id from IssuanceG where id = 6),(select $node_id from ReadersG where id = 5)),
((select $node_id from IssuanceG where id = 7),(select $node_id from ReadersG where id = 6)),
((select $node_id from IssuanceG where id = 8),(select $node_id from ReadersG where id = 7)),
((select $node_id from IssuanceG where id = 9),(select $node_id from ReadersG where id = 8)),
((select $node_id from IssuanceG where id = 10),(select $node_id from ReadersG where id = 9)),
((select $node_id from IssuanceG where id = 11),(select $node_id from ReadersG where id = 10))

insert into [Contains]
values
((select $node_id from IssuanceG where id = 2),(select $node_id from BooksG where id = 2)),
((select $node_id from IssuanceG where id = 3),(select $node_id from BooksG where id = 3)),
((select $node_id from IssuanceG where id = 4),(select $node_id from BooksG where id = 4)),
((select $node_id from IssuanceG where id = 5),(select $node_id from BooksG where id = 5)),
((select $node_id from IssuanceG where id = 6),(select $node_id from BooksG where id = 6)),
((select $node_id from IssuanceG where id = 7),(select $node_id from BooksG where id = 7)),
((select $node_id from IssuanceG where id = 8),(select $node_id from BooksG where id = 8)),
((select $node_id from IssuanceG where id = 9),(select $node_id from BooksG where id = 9)),
((select $node_id from IssuanceG where id = 10),(select $node_id from BooksG where id = 10)),
((select $node_id from IssuanceG where id = 11),(select $node_id from BooksG where id = 11))

select * from WrittenBy
select * from PublishedBy
select * from IssuedBy
select * from [Contains]
select * from StudyingIn

-- Запросы из второй части 3 лабы

-- a)  Найти самые популярные издания

select 
	p1.id as publisher_id,
	sum(b1.amount) as books_amount
from BooksG b1, PublishedBy pb, PublishersG p1
where match(b1-(pb)->p1)
group by p1.id
order by books_amount desc

-- b) Найти темы, по которым все экземпляры книг находятся на руках

begin transaction

insert into issuanceG
values
('2023-03-10', NULL, '2023-02-24', 2)

insert into IssuedBy
values
((select $node_id from IssuanceG where id = 25), (select $node_id from ReadersG where id = 1))

insert into [Contains]
values
((select $node_id from IssuanceG where id = 25),(select $node_id from BooksG where id = 10))

select * from IssuanceG
select * from IssuedBy
select * from [Contains]

select
	theme
from BooksG b1, [Contains] c, IssuanceG i
where match(i-(c)->b1)
group by theme
having sum(books_amount) = max(amount)

rollback

-- c) Составить список книг по указанной теме

select theme, STRING_AGG([name], ',') books
from BooksG
group by theme

-- d) Составить список должников, у которых срок долга > 1 месяца (ФИО, шифр, автор, название, дата сдачи), 
-- отсортировать по убыванию срока долга (т.е., в начале – самые злостные должники)

select
	r1.id,
	r1.name,
	sum(books_amount)
from IssuanceG i1, IssuedBy ib1, ReadersG r1
where match(i1-(ib1)->r1) and i1.actual_return_date is null and datediff(day, i1.return_date, cast(getdate() as date)) >= 30
group by r1.id, r1.name

-- e) Для каждой учебной группы выдать количество книг, взятых с начала текущего года,
-- количество должников

select
	g1.id,
	g1.name,
	sum(books_amount) as [Количество взятых книг],
	count(case when 
		i1.actual_return_date is null and
		i1.return_date < getdate()
		then 1 end) as [Количество должников]
from GroupsG g1, ReadersG r1, StudyingIn si1, IssuanceG i1, IssuedBy ib1
where match(i1-(ib1)->r1-(si1)->g1)
group by g1.id, g1.name

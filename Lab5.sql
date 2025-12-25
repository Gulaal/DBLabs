create role LibAdmin

-- Директор библиотеки имеет доступ к данным из каждой таблицы
grant select on Issuance to LibAdmin with grant option
grant select on Authors to LibAdmin with grant option
grant select on BookAuthor to LibAdmin with grant option
grant select on Books to LibAdmin with grant option
grant select on Groups to LibAdmin with grant option
grant select on Publishers to LibAdmin with grant option
grant select on Readers to LibAdmin with grant option

-- Директор может заказывать книги, которых недостает
grant insert on Authors to LibAdmin with grant option
grant insert on BookAuthor to LibAdmin with grant option
grant insert on Books to LibAdmin with grant option
grant insert on Publishers to LibAdmin with grant option

-- Директор может менять информацию о книгах
grant update on Books to LibAdmin with grant option
grant delete on Books to LibAdmin with grant option
grant delete on Authors to LibAdmin with grant option

-- Директор имеет доступ к некоторым процедурам и функциям (которые используются для статистики)
grant execute on dbo.uspBestDay to LibAdmin with grant option
grant execute on dbo.uspBestReader to LibAdmin with grant option
grant execute on dbo.uspDebtorsPerYear to LibAdmin with grant option
grant execute on dbo.BookRating to LibAdmin with grant option

create role LibWorker

-- Работник библиотеки имеет доступ ко всем таблицам, связанным с выдачей книг
grant select on Publishers to LibWorker
grant select on Readers to LibWorker
grant select on Issuance to LibWorker
grant select on Authors to LibWorker
grant select on BookAuthor to LibWorker
grant select on Books to LibWorker
grant select on Groups to LibWorker

-- Работник может изменять данные книг
grant update on Authors to LibWorker
grant update on BookAuthor to LibWorker
grant update on Books to LibWorker
grant update on Publishers to LibWorker
grant update on Authors to LibWorker

-- Работник может добавлять и изменять читателей
grant insert on Readers to LibWorker
grant update on Readers to LibWorker
grant delete on Readers to LibWorker

-- Работник может добавлять и изменять информацию о выдаче
grant insert on Issuance to LibWorker
grant update on Issuance to LibWorker

-- Работник может использовать функции для работы
grant select on dbo.FindDebtors to LibWorker
grant select on dbo.FindBooks to LibWorker

-- Создаю имя входа для директора. (Имя входа для рабочего создано через интерфейс SSMS)
create login [Admin]
with password = '1234567',
default_database = LocalDataBase,
check_expiration = off

-- Создаю пользователей для соответствующих имен входа
create user User_Worker
for login Worker

create user User1_Admin
for login [Admin]

-- Присваиваю роли созданным пользователям
alter role LibAdmin
add member User1_Admin

alter role LibWorker
add member User_Worker

------------------- Маскирование -------------------
-- 1.
alter table Readers
alter column [name] add masked with (function = 'default()')

grant unmask to LibAdmin
deny unmask to LibWorker

-- 2.

create or alter function dbo.FakeNames(@realName varchar(100))
returns varchar(100)
as
begin
	declare @FakeNamesTable table (id int identity(1,1), fakeName varchar(100))
	insert into @FakeNamesTable
	values
	('Иванов'), ('Петров'), ('Сидоров'), ('Кузнецов'), ('Попов'),
    ('Соколов'), ('Лебедев'), ('Козлов'), ('Новиков'), ('Морозов'),
    ('Волков'), ('Соловьев'), ('Васильев'), ('Зайцев'), ('Павлов')
	return (select fakeName from @FakeNamesTable where id = ABS(CHECKSUM(@realName)) % 15 + 1)
end

create view MaskedAuthorsWorkers
as
select
	id,
	dbo.FakeNames([name]) as name
from Authors

create view AuthorsAdmin
as
select
	id,
	[name]
from Authors

grant select on MaskedAuthorsWorkers to LibWorker
grant select on AuthorsAdmin to LibAdmin
deny select on AuthorsAdmin to LibWorker
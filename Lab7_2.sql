use [LocalDataBase]

-- read uncommitted
-- Потерянные изменения
-- Окно 2
set transaction isolation level read uncommitted
begin transaction
declare @amount2 int
select @amount2 = amount from books where id = 1  -- читаем 10
update books set amount = @amount2 - 2 where id = 1  -- пишем 8
select amount from books where id=1
commit


UPDATE Books SET amount = 10 WHERE id = 1

-- Грязное чтение
-- Окно 2
set transaction isolation level read uncommitted
begin transaction
declare @price int
select @price = price from books where id = 1 --price = 500
waitfor delay '00:00:05'
update books set price = @price + 50 where id = 1
commit
select price from Books where id =1 

-- read commited

-- Грязное чтение
-- Окно 2
set transaction isolation level read committed
begin transaction
declare @price int
select @price = price from books where id = 1 --price = 500
waitfor delay '00:00:05'
update books set price = @price + 50 where id = 1
commit
select price from Books where id =1 

-- Неповторяющееся чтение
-- Окно 2
set transaction isolation level read committed
begin transaction
update books set price = price + 100 where id = 1
commit

-- repeatable read

-- Неповторяющееся чтение
-- Окно 2
set transaction isolation level repeatable read
begin transaction
update books set price = price + 100 where id = 1
commit

-- Фантом
-- Окно 2
set transaction isolation level repeatable read


-- Serializable
set transaction isolation level serializable
begin transaction
insert into Authors
values
('Новый Автор 2')
commit

select * from authors
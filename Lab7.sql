--Задание 1

--Используя базу, полученную в лабораторной 2, создать транзакцию, произвести ее откат и фиксацию. 
--Показать, что данные существовали до отката, удалились после отката, снова были добавлены, и затем были успешно зафиксированы. 
--При необходимости используйте точки сохранения и вложенные транзакции.

-- Создание первой транзакции + откат
begin transaction
select * from Authors
insert into Authors
values
('Колесов Андрей Юрьевич')
select * from Authors
rollback
select * from Authors

-- Создание второй транзакции + фиксация
begin transaction
select * from Authors
insert into Authors
values
('Колесов Андрей Юрьевич')
select * from Authors
commit transaction
select * from Authors

--Задание 2
--Подготовить SQL-скрипты для выполнения проверок изолированности транзакций. 
--Ваши скрипты должны работать с одной из таблиц, созданных в лабораторной работе №2.

-- read uncommitted

-- Потерянные изменения
-- Окно 1
set transaction isolation level read uncommitted
begin transaction
declare @amount int
select @amount = amount from books where id = 1  -- читаем 10
waitfor delay '00:00:05'
-- здесь должны были проверить, что amount не изменился
update books set amount = @amount - 1 where id = 1  -- пишем 9
select amount from books where id=1
commit

-- Грязное чтение
-- Окно 1
set transaction isolation level read uncommitted
begin transaction
declare @price int
select @price = price from books where id = 1 --читаем 500
update books set price = @price + 100 where id = 1--добавляем 100
waitfor delay '00:00:05'
rollback
select price from books where id = 1

-- read commited

-- Грязное чтение
-- Окно 1
set transaction isolation level read committed
begin transaction
declare @price int
select @price = price from books where id = 1 --читаем 500
update books set price = @price + 100 where id = 1--добавляем 100
waitfor delay '00:00:05'
rollback
select price from books where id = 1

-- Неповторяющееся чтение
-- Окно 1
set transaction isolation level read committed
begin transaction
select price from books where id = 1
waitfor delay '00:00:05'
select price from books where id = 1

-- repeatable read

-- Неповторяющееся чтение
-- Окно 1
set transaction isolation level repeatable read
begin transaction
select price from books where id = 1
waitfor delay '00:00:05'
select price from books where id = 1
commit transaction

-- Фантом
-- Окно 1
set transaction isolation level repeatable read
begin transaction
select count(*) from Authors -- Выдаст количество авторов = 11
waitfor delay '00:00:05'
select count(*) from Authors

UPDATE Books SET price = 500.00 WHERE id = 1

-- Serializable
-- Фантом
-- Окно 1
set transaction isolation level serializable
begin transaction
select count(*) from Authors -- Выдаст количество авторов = 12
waitfor delay '00:00:05'
select count(*) from Authors
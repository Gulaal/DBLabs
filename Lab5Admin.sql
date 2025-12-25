-- Директор может видеть все данные во всех таблицах
select * from Authors 
select * from BookAuthor
select * from Books
select * from Groups
select * from Issuance
select * from Publishers
select * from Readers

-- Директор может закупать книги в библиотеку
begin transaction
select * from Books
insert into Books
values
('1', '1', 1, 1, 1)
select * from Books
rollback

-- Директор может использовать некоторые процедуры
exec dbo.uspBestDay
-- Но не может использовать некоторые функции
select * from dbo.FindDebtors(1)

-- Проверка маскирования
select * from Readers
select * from MaskedAuthorsWorkers
select * from AuthorsAdmin
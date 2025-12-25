-- Создать  4 различных хранимых процедуры

-- a) Процедура без параметров, возвращающая список должников по годам

create proc uspDebtorsPerYear as
select
	year(i.return_date) [year],
	i.reader_id,
	r.group_id,
	r.name
from Issuance i join Readers r on r.id = i.reader_id
where i.actual_return_date is null
order by [year]

exec uspDebtorsPerYear

-- b) Процедура, на входе получающая шифр книги и формирующая список читателей, у кого эта книга на руках (отдельно - должники)

create proc uspBookOwners
	@bookId int
as
select
	i.book_id,
	b.name,
	i.books_amount,
	i.reader_id,
	i.return_date,
	IIF(DATEDIFF(day, return_date, getdate()) < 0, 'Не должник', 'Должник') [status]
from Issuance i join Books b on b.id = i.book_id
where i.actual_return_date is null and i.book_id = @bookId

exec uspBookOwners 4

--insert into Issuance ([reader_id], [book_id], [return_date], [actual_return_date], [issuance_date], [books_amount])
--values
--(1, 4, '2023-01-20', NULL, '2022-11-05', 1),
--(1, 1, '2026-01-20', NULL, '2025-11-05', 1),
--(2, 2, '2026-01-20', NULL, '2025-11-05', 1),
--(3, 3, '2026-01-20', NULL, '2025-11-05', 1),
--(4, 4, '2026-01-20', NULL, '2025-11-05', 2)

-- c) Процедура, получающая дату как входной параметр, выходной параметр – фамилия читателя, взявшего наибольшее количество книг в этот день

create or alter proc uspBestReader
	@date date,
	@name nvarchar(50) output
as
select top 1
	@name = r.name
from 
	(select
		reader_id,
		sum(books_amount) amount
	from Issuance i
	where cast(issuance_date as date) = @date
	group by reader_id) as result 
join 
	Readers r on r.id = result.reader_id
order by result.amount desc
return

declare @result nvarchar(50)
exec uspBestReader '2023-01-10', @name = @result output
select @result

-- d) Процедура, которая ищет день с наибольшим количеством взятых книг и выдает фамилию читателя, взявшего наибольшее количество книг в этот день (с использованием вызова предыдущей процедуры)

create or alter proc uspBestDay as

declare @maxDate date
declare @bestReader nvarchar(100)
select top 1
	@maxDate = issuance_date
from Issuance
group by issuance_date
order by sum(books_amount) desc

declare @bestReaderTable table
(
	reader_name varchar(100)
);

insert into @bestReaderTable
exec uspBestReader @maxDate, @name = @bestReader output

select
	@maxDate,
	@bestReader

exec uspBestDay

-- Создать 3 пользовательских функции

-- a) Скалярная функция, возвращающая рейтинг книги с заданным шифром

create function dbo.BookRating
(
	@book_id int
)
returns int
as
begin
	declare @rating int
	select 
		@rating=sum(books_amount)
	from Issuance
	where book_id = @book_id
	group by book_id

	return @rating
end

select dbo.BookRating(4)

-- b) Inline-функция, возвращающая список литературы по заданным разделу(Раздела нет, буду искать по издателю), теме и автору 

select * from Books
select * from BookAuthor

create function dbo.FindBooks
(
	@publisher_id int,
	@theme nvarchar(50),
	@author_id int
)
returns table
as
return (
	select
		b.id as book_id,
		b.name as book_name,
		b.theme,
		a.name as author_name,
		p.name as publisher_name
	from Books b
	join BookAuthor ba on b.id = ba.book_id
	join Authors a on ba.author_id = a.id
	join Publishers p on p.id = b.publisher_id
	where p.id = @publisher_id and b.theme = @theme and a.id = @author_id
)

select *
from dbo.FindBooks(4, 'Роман', 4)

-- 	c) Multi-statement-функция, возвращающая список должников по группам с упорядочением по количеству несданных вовремя книг

create function dbo.FindDebtors
(
	@group_id int
)
returns @DebtorsTable table
(
	reader_id int,
	reader_name varchar(50),
	amount int
)
as
begin
	insert into @DebtorsTable
	select
		r.id,
		r.name,
		sum(i.books_amount) amount
	from Issuance i
	join Readers r on r.id = i.reader_id
	join Groups g on r.group_id = g.id
	where g.id = @group_id and ((actual_return_date is null and DATEDIFF(day, return_date, GETDATE()) > 0) or DATEDIFF(day, return_date, actual_return_date) > 0)
	group by r.id, r.name
	order by amount desc
	return
end

select
	*
from dbo.FindDebtors(1)

-- Создать  3 триггера

-- a) Триггер любого типа на добавление новой книги к списку взятых книг – если читатель является должником, то книга не добавляется (т.е., не выдается этому читателю)

--insert into Issuance ([reader_id], [book_id], [return_date], [actual_return_date], [issuance_date], [books_amount])
--values
--(1, 4, '2023-01-20', NULL, '2022-11-05', 1),

create trigger trigIssuanceBooks
on Issuance
instead of insert
as
begin
	insert into Issuance(reader_id, book_id, return_date, actual_return_date, issuance_date, books_amount)
	select
		i.reader_id,
		i.book_id,
		i.return_date,
		i.actual_return_date,
		i.issuance_date,
		i.books_amount
	from inserted i
	where not exists(
		select
			*
		from Issuance i2
		where i.reader_id = i2.reader_id and (actual_return_date is null and datediff(day, return_date, GETDATE()) > 0)
		)
end


select * from Issuance
where actual_return_date is null and datediff(day, return_date, GETDATE()) > 0
order by reader_id

select * from Issuance
where reader_id = 2

insert into Issuance
values 
(1, 4, '2026-01-20', NULL, '2022-11-05', 1),
(2, 4, '2026-01-20', NULL, '2022-11-05', 1)

-- b) Последующий триггер на изменение информации о книге, который следит за изменением шифра: если была попытка изменить шифр книги, то такое изменение отменяется.

create or alter trigger  trigChangeBookId
on Books
after update
as
begin
	if update(name)
    begin
		raiserror('Изменение ID книги запрещено!', 16, 1)		
	end
end

disable trigger trigChangeBookId on Books

enable trigger trigChangeBookId on Books

update books
set name = '1'
where id = 1

select *
from Books

-- c) Замещающий триггер на операцию удаления читателя – если у него на руках находятся несданные книги, то выдается соотв. сообщение, и читатель не удаляется

create or alter trigger trigDeleteReader
on Readers
instead of delete
as
begin
    delete from Readers
    where id in (
        select d.id
        from deleted d
        where not exists (
            select 1
            from Issuance i
            where i.reader_id = d.id 
              and i.actual_return_date is null
        )
    )
end

select * from Issuance

begin transaction
	select * from Readers

	delete from Readers
	where id = 5 or id = 1 or id = 4

	select * from Readers
rollback

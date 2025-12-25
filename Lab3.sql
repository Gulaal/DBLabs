use [LocalDataBase]
-- ЧАСТЬ 2
-- a)  Найти самые популярные издания

select Publishers.id as publisher_id, sum(Books.amount) as books_amount
from Publishers left join Books on Books.publisher_id = Publishers.id
group by Publishers.id
order by books_amount desc

-- b) Найти темы, по которым все экземпляры книг находятся на руках

select A.theme
from (
	select theme, sum(amount) amount  -- Отношение, в котором хранится количество книг по каждой теме
	from Books
	group by theme
) as A
join
(
select theme, books_amount
from (
	select book_id, sum(books_amount) books_amount -- Отношение, в котором хранится количество всех несданных книг по темам
	from Issuance
	where actual_return_date is null
	group by book_id
	) as I join Books on I.book_id = Books.id
) B on A.theme = B.theme
where amount = books_amount

-- where I.actual_return_date is null or DATEDIFF(minute, CAST(GETDATE() AS date), return_date) < 0

-- c) Составить список книг по указанной теме

select theme, STRING_AGG([name], ',') books
from Books
group by theme

select [name]
from Books
where theme = 'Роман'

-- d) Составить список должников, у которых срок долга > 1 месяца (ФИО, шифр, автор, название, дата сдачи), отсортировать по убыванию срока долга (т.е., в начале – самые злостные должники)

select reader_name, I.book_id, author_name, I.actual_return_date, I.return_date, I.[datediff], cast(GETDATE() as date) as [current_date]
from (
	select Readers.name as reader_name, Issuance.book_id, Issuance.actual_return_date, Issuance.return_date, DATEDIFF(DAY, return_date, cast(GETDATE() as date)) as [datediff] 
	from Issuance join -- Отношение, в которое отбирается информация по читателям и датам 
	Readers on Issuance.reader_id = Readers.id 
	where actual_return_date is null and DATEDIFF(DAY, return_date, cast(GETDATE() as date)) >= 30)
	as I 
join (
	select book_id, Authors.name as author_name 
	from BookAuthor join -- Отношение, в которое отбирается информация по авторам
	Authors on Authors.id = BookAuthor.author_id
	) as A
on A.book_id = I.book_id
order by [datediff] desc

-- where DATEDIFF(MONTH, actual_return_date, return_date) < 0 or actual_return_date is null

-- e) Для каждой учебной группы выдать количество книг, взятых с начала текущего года,
-- количество должников
select * from Issuance

select A.group_id, A.books_amount, B.with_debt
from
	(select group_id, count(*) as books_amount
	from Issuance join 
	Readers on Issuance.reader_id = Readers.id
	where year(issuance_date) = 2025
	group by Readers.group_id) as A
join
	(select Readers.group_id, count(distinct reader_id) as with_debt
	from Issuance join Readers on Issuance.reader_id = Readers.id
	where actual_return_date is null
	group by Readers.group_id) as B on A.group_id = B.group_id

select * from Authors
select * from BookAuthor
select * from Books
select * from Groups
select * from Issuance
select * from Readers
select * from Publishers

--ЧАСТЬ 1
--1. Выборка из одной таблицы.
--1.1 Выбрать из произвольной таблицы данные и отсортировать их по двум  произвольным имеющимся в таблице признакам (разные направления сортировки)

select *
from Books 
order by amount desc, price asc -- Сортировка по количеству и цене

--1.2 Выбрать из произвольной таблицы те записи, которые удовлетворяют условию отбора (where). Привести 2-3 запроса.

select *
from Books
where price < 400

select *
from Issuance
where book_id = 3

select *
from Issuance -- Книги, которые не сдали
where actual_return_date is null

--1.3 Привести примеры 2-3 запросов с использованием агрегатных функций (count, max, sum и др.) с группировкой и без группировки.

select sum(books_amount) sum1
from Issuance -- Количество книг, которые не сдали
where actual_return_date is null

select sum(books_amount) sum2
from Issuance -- Количество книг, которые сдали
where actual_return_date is not null

select book_id, sum(books_amount) sum3
from  Issuance -- Количество каждой книги (которую хоть раз брали)
group by book_id

--1.4  Привести примеры подведения подытога с использованием GROUP BY [ALL] [ CUBE | ROLLUP](2-3 запроса). В ROLLUP и CUBE использовать не менее 2-х столбцов.

select book_id, sum(books_amount) sum1
from  Issuance -- Количество каждой книги (которую хоть раз брали)
group by book_id

select isnull(cast(book_id as varchar), 'Общее количество книг') book_id, sum(books_amount) as amount
from  Issuance -- Количество каждой книги + общее количество книг
group by rollup(book_id, books_amount)

select 
    isnull(g.name, 'ВСЕ ГРУППЫ') as [Группа],
    isnull(b.theme, 'ВСЕ ТЕМЫ') as [Тема],
    count(*) as [Количество выдач], -- Статистика количества выдач по группам читателей и темам книг
    sum(i.books_amount) as [Количество книг]
from Issuance i
join Readers r on i.reader_id = r.id
join Groups g on r.group_id = g.id
join Books b on i.book_id = b.id
where year(i.issuance_date) = 2025
group by cube(g.name, b.theme)
order by 
    case when g.name is null then 1 else 0 end,
    g.name,
    case when b.theme is null then 1 else 0 end,
    b.theme;

--1.5 Выбрать из таблиц информацию об объектах, в названиях которых нет заданной последовательности букв (LIKE).

select *
from Readers -- Люди с фамилией Иванов
where name like('Иванов%')

-- 2. Выборка из нескольких таблиц.
--2.1 Вывести информацию подчиненной (дочерней) таблицы, заменяя коды(значения внешних ключей) соответствующими символьными значениями из
--	родительских таблиц. Привести 2-3 запроса с использованием классического подхода соединения таблиц (where).

select r.name, g.name 
from Readers r, Groups g -- Выборка читатель / название группы
where r.group_id = g.id

select b.name, p.name
from Books b, Publishers p -- Выборка книга / издатель
where b.publisher_id = p.id

--2.2. Реализовать запросы пункта 2.1 через внутреннее соединение inner join.

select r.name, g.name 
from Readers r join Groups g 
on r.group_id = g.id

select b.name, p.name
from Books b join Publishers p
on b.publisher_id = p.id

--2.3. Левое внешнее соединение left join. Привести 2-3 запроса.

select r.name, i.book_id, i.books_amount, i.actual_return_date
from Readers r left join Issuance i on i.reader_id = r.id -- Выборка, содержащая читателей, которые не брали книги

select g.name, count(r.id) as amount
from Groups g left join Readers r on g.id = r.group_id -- Выборка, содержащая группы, в которых нет учеников
group by g.name

--2.4. Правое внешнее соединение right join. Привести 2-3 запроса

--(Те же самые запросы, что и в 2.3, только с использованием right join)
select r.name, i.book_id, i.books_amount, i.actual_return_date
from Issuance i right join Readers r on i.reader_id = r.id

select g.name, count(r.id) as amount
from Readers r right join Groups g on g.id = r.group_id
group by g.name

--2.5. Привести примеры 2-3 запросов с использованием агрегатных функций и группировки.

select i.book_id, sum(b.price * i.books_amount) as price
from Books b left join Issuance i on b.id = i.book_id -- Общая цена для каждой книги
group by i.book_id

select book_id, sum(books_amount) as amount
from  Books b left join Issuance i on b.id = i.book_id -- Количество выдачи каждой книги
group by i.book_id

--2.6. Привести примеры 2-3 запросов с использованием группировки и условия отбора групп (Having).

select i.book_id, sum(b.price * i.books_amount) as price
from Books b left join Issuance i on b.id = i.book_id -- Книги, с общей ценой <= 3500
group by i.book_id
having sum(b.price * i.books_amount) <= 3500

select 
    b.theme,
    count(*) as [Количество выдач],
    count(distinct i.reader_id) as [Количество уникальных читателей]
from Books b
join Issuance i ON b.id = i.book_id -- Темы, которые брались более 5 раз в 2025 году
where year(i.issuance_date) = 2025
group by b.theme
having count(*) > 5
order by [Количество выдач] desc;

--2.7. Привести примеры 3-4 вложенных (соотнесенных, c использованием IN, EXISTS) запросов.

select id, name, group_id
from Readers -- Читатели, которые брали книги в 2025 году
where id in (
    select distinct reader_id
    from Issuance
    where year(issuance_date) = 2025
)
order by name;

select id, name, theme
from Books b -- Книги, которые брали хотя бы раз
where exists (
    select 1
    from Issuance i
    where i.book_id = b.id
)
order by name;

select Publishers.id as publisher_id, sum(books_amount) as books_amount
from Publishers join (
	select Books.publisher_id, books_amount 
	from Books join Issuance on Issuance.book_id = Books.id) -- Самые популярные издания
	as B 
	on Publishers.id = B.publisher_id 
group by Publishers.id
order by sum(books_amount) desc

--3. Представления
--3.1  На основе любых запросов из п. 2 создать два представления (VIEW).

create view PriceSum as
select i.book_id, sum(b.price * i.books_amount) as price
from Books b left join Issuance i on b.id = i.book_id -- Общая цена для каждой книги
group by i.book_id

select * from PriceSum

create view RecentReaders as
select id, name, group_id
from Readers -- Читатели, которые брали книги в 2025 году
where id in (
    select distinct reader_id
    from Issuance
    where year(issuance_date) = 2025
)

select * from RecentReaders

--3.2  Привести примеры использования общетабличных выражений (СТЕ) (2-3 запроса)
with PopularPublishers_CTE([publisher_id], books_amount)
as(
	select Publishers.id as publisher_id, sum(books_amount) as books_amount
	from Publishers join (
		select Books.publisher_id, books_amount 
		from Books join Issuance on Issuance.book_id = Books.id) -- Самые популярные издания
		as B 
		on Publishers.id = B.publisher_id 
	group by Publishers.id
)
select * from PopularPublishers_CTE

with ThemeAmount(theme, amount) as (
	select theme, sum(amount) amount  -- Отношение, в котором хранится количество книг по каждой теме
	from Books
	group by theme
),
Temp(theme, books_amount) as (
	select theme, books_amount
	from (
		select book_id, sum(books_amount) books_amount -- Отношение, в котором хранится количество всех несданных книг по темам
		from Issuance
		where actual_return_date is null
		group by book_id
		) as I join Books on I.book_id = Books.id
	)

select Temp.theme
from ThemeAmount join Temp on ThemeAmount.theme = Temp.theme
where amount = books_amount

--4. Функции ранжирования
--4.1 Привести примеры 3-4 запросов с использованием ROW_NUMBER, RANK, DENSE_RANK (c  PARTITION BY и без)

select 
	rank() over(order by count(b.id) desc) as place, -- Выборка книг с рангом по количеству взятых книг (С пропуском мест)
	b.name,	
	count(*) as amount
from Issuance as i right join Books as b on i.book_id = b.id
group by b.id, b.name

select 
	dense_rank() over(order by count(b.id) desc) as place, -- Выборка книг с рангом по количеству взятых книг (Без пропуска мест)
	b.name,	
	count(*) as amount
from Issuance as i right join Books as b on i.book_id = b.id
group by b.id, b.name

select 
    theme,
    name,
    price,
    row_number() over (partition by theme order by price desc) as place_in_theme -- Нумерация каждой книги по цене внутри своей темы
from Books
order by theme, place_in_theme;

--6. Использование CASE, PIVOT и UNPIVOT.
--6.1 Привести примеры получения сводных (итоговых) таблиц с использованием CASE

select 
	theme,
	count(*) as amount,
	sum(case when price < 300 then 1 else 0 end) as cheap,
	sum(case when price >= 300 then 1 else 0 end) as expensive -- Распределение книг на дорогие и дешевые в зависимоти от цены
from Books
group by theme 

select name, theme, price
from Books

--6.2 Привести примеры получения сводных (итоговых) таблиц с использованием PIVOT и UNPIVOT.

select *
from (
    select 
        p.name as publisher,
        b.theme as theme,
        COUNT(*) as amount
    from Books b
    join Publishers p on b.publisher_id = p.id
    group by p.name, b.theme
) as source_table
pivot (
    sum(amount)
    for theme in ([История], [Фэнтези], [Поэма], [Пьеса], [Роман], [Ужасы])
) as pivot_table
order by publisher;

select publisher_id, count(b.theme)
from Books b right join Publishers p on p.id = b.publisher_id
group by b.publisher_id

with publisher_theme as
(
	select *
	from (
		select 
			p.name as publisher,
			b.theme as theme,
			COUNT(*) as amount
		from Books b
		join Publishers p on b.publisher_id = p.id
		group by p.name, b.theme
	) as source_table
	pivot (
		sum(amount)
		for theme in ([История], [Фэнтези], [Поэма], [Пьеса], [Роман], [Ужасы])
	) as pivot_table
)

select publisher, theme, amount
from publisher_theme
unpivot ( 
	amount -- Переворачиваем пршлый запрос обратно (Ничего лучше не придумал)
	for theme in ([История], [Фэнтези], [Поэма], [Пьеса], [Роман], [Ужасы])
) as unpivot_table

-- 5. Объединение, пересечение, разность

-- 5.1 Привести примеры 3-4 запросов с использованием UNION / UNION ALL, EXCEPT, INTERSECT. Данные  в одном из запросов отсортируйте по произвольному признаку.

select name as Название_книги, theme as Тема, price as Цена
from Books
where theme = 'Фэнтези'

union -- Все книги темы 'Фэнтези' и 'Роман'

select name, theme, price
from Books
where theme = 'Роман'

order by Цена desc;



select name, 'expensive book' as category, price
from Books
where price >= 500

union all -- Книги дороже 500 и книги определенного издателя 

select b.name, 'Издательство Эксмо' as category, price
from Books b
join Publishers p on b.publisher_id = p.id
where p.name = 'Эксмо'

order by name;


select distinct r.name as Читатель
from Readers r
join Issuance i on r.id = i.reader_id

except -- Читатели, которые никогда не брали книги с темой Фэнтези

select distinct r.name
from Readers r
join Issuance i on r.id = i.reader_id
join Books b on i.book_id = b.id
where b.theme = 'Фэнтези'

order by Читатель;
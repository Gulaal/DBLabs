-- У Рабочего нет прав на вставку в эту таблицу
begin transaction
insert into Authors ([name])
values
('Колесов Андрей Юрьевич')
rollback

-- Но есть права на изменение
begin transaction
select * from Authors
update Authors
set name = 'Колесов Андрей Юрьевич'
where id = 1
select * from Authors
rollback

-- Работник может использовать некоторые функции
select * from dbo.FindDebtors(1)

-- Проверка маскирования
select * from Readers
select * from MaskedAuthorsWorkers
select * from AuthorsAdmin
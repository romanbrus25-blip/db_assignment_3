1. What is the difference between a function and a procedure in PostgreSQL?
Функція обов'язково повертає якесь значення і її можна викликати прямо всередині select. 
Процедура нічого не повертає, викликається через call, вміє керувати транзакціями.
2. Can a trigger be executed manually? Why or why not?
Ні, вручну тригер запустити не можна. Він автоматично спрацьовує лише тоді, коли відбувається якась подія.
3. What are the advantages and disadvantages of storing business logic inside the database?
Перевага у тому, що все працює швидко і логіка захищена від помилок у коді на бекенді. 
Недолік у тому, що такий код важче тестувати й переносити на іншу базу даних.
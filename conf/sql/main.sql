--------------------------------------------------
-- Pending books table.  This table holds
-- Records pertaining to books that are being
-- processed
--------------------------------------------------
CREATE SEQUENCE books_pending_seq;
create table books_pending 
( 
 id integer default nextval('books_pending_seq') primary key,		-- id column
 user_name varchar(40) not null,					-- the person who submitted the book
 user_email varchar(40) not null,					-- the email of the person whom submitted the book
 book_title varchar(150) not null,					-- the title of the book
 file_location varchar(50) not null,					-- the directory where the book is located
 may_use smallint null,							-- do we have permission to put the book on the site
 stage smallint not null,						-- what stage are we in processing
 date_submitted timestamp default now(),				-- when was the book submitted
);
create index books_pending_indx1 on books_pending(stage);
create index books_pending_indx2 on books_pending(date_submitted);

--------------------------------------------------
-- log of the processing that occurs with pending books
-------------------------------------------------

CREATE SEQUENCE books_pending_log_seq;
create table books_pending_log
(
 id integer default nextval('books_pending_log_seq') primary key,		-- id column
 book_id integer references books_pending(id)
	on delete cascade
	on update cascade,
 error smallint null,
 message text null,
 stage smallint not null,
 logged_date timestamp default now()
);
create index books_pending_log_indx1 on books_pending_log(book_id);



--------------------------------------------------
-- table holds
-- Records pertaining to authors who have books 
-- published on the site ( read: dead dudes :)
--------------------------------------------------
drop SEQUENCE authors_seq;
CREATE SEQUENCE authors_seq;
drop table authors;
create table authors
(
 id integer default nextval('authors_seq') primary key,		-- id column
 first_name varchar(50) not null,
 last_name varchar(50) not null,
 middle_name varchar(50) null
);
create index authors_indx1 on authors(first_name);
create index authors_indx2 on authors(last_name);

--------------------------------------------------
-- Pending books table.  This table holds
-- Records pertaining to books that are on the site
--------------------------------------------------
drop SEQUENCE books_seq;
CREATE SEQUENCE books_seq;
drop table books;
create table books 
( 
 id integer default nextval('books_seq') primary key,		-- id column
 location varchar(150) not null,					-- the directory where the book is located
 redo smallint not null,					-- what stage are we in processing
 title varchar(60) not null,
 author integer references authors(id)
	on delete cascade
	on update cascade,
 date_submitted timestamp default now()				-- when was the book submitted
);
create index books_indx1 on books(redo);


--------------------------------------------------
-- log of the processing that occurs with book
-- on main site.
-------------------------------------------------
CREATE SEQUENCE books_log_seq;
create table books_log
(
 id integer default nextval('books_log_seq') primary key,		-- id column
 book_id integer references books(id)
	on delete cascade
	on update cascade,
 error smallint null,
 message text null,
 stage smallint not null,
 logged_date timestamp default now()
);
create index books_log_indx1 on books_log(book_id);

create table books_redo_log
(
 book_id  integer references books(id)
	on delete cascade
	on update cascade,
 stage smallint not null,
 logged_date timestamp default now()
);
create unique index books_redo_log_indx1 on books_redo_log(book_id,stage);

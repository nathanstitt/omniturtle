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


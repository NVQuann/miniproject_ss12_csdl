drop database if exists social_network_db;
create database social_network_db;
use social_network_db;

-- bảng users
create table users (
    user_id int auto_increment primary key, 
    username varchar(50) not null unique, 
    `password` varchar(255) not null, 
    email varchar(100) not null unique, 
    created_at datetime default current_timestamp 
);

-- bảng posts
create table posts (
    post_id int auto_increment primary key, 
    user_id int not null, 
    content text not null, 
    created_at datetime default current_timestamp, 
	foreign key (user_id) references users(user_id) on delete cascade
);

-- bảng comments
create table comments (
    comment_id int auto_increment primary key, 
    post_id int not null, 
    user_id int not null, 
    content text not null, 
    created_at datetime default current_timestamp, 
    foreign key (post_id) references posts(post_id) on delete cascade,
    foreign key (user_id) references users(user_id) on delete cascade
);

-- bảng friends
create table friends (
    user_id int not null,
    friend_id int not null, 
    `status` varchar(20) default 'pending',
    primary key(user_id, friend_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (friend_id) references users(user_id) on delete cascade,
    check(`status` in ('pending', 'accepted')),
    check(user_id <> friend_id)
);

-- bảng likes
create table likes (
    user_id int not null, 
    post_id int not null,

    primary key(user_id, post_id),

    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (post_id) references posts(post_id) on delete cascade
);

-- tạo index
create index idx_post_created_at
on posts(created_at);

-- view thông tin user
create view vw_userinfo as
select 
    user_id,
    username,
    email,
    created_at
from users;

-- view thống kê bài viết
create view vw_poststatistics as
select
    p.post_id, 
    p.content, 
    u.username, 
    count(distinct l.user_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
group by p.post_id, p.content, u.username;

delimiter $$

-- procedure thêm user
create procedure sp_adduser(
    in p_username varchar(50),
    in p_password varchar(255), 
    in p_email varchar(100),
    out p_message varchar(100) 
)
begin
    if exists (select * from users
        where email = p_email
    ) then
        set p_message = 'email da duoc su dung';
    else
        insert into users(username, password, email)
        values(p_username, p_password, p_email);
        set p_message = 'dang ky thanh cong';
    end if;
end $$

-- procedure tạo bài viết
create procedure sp_createpost(in p_user_id int, in p_content text, out p_post_id int)
begin
    insert into posts(user_id, content)
    values(p_user_id, p_content);
    set p_post_id = last_insert_id();
end $$

-- procedure lấy danh sách bạn bè
create procedure sp_getfriends(in p_user_id int, in p_limit int, in p_offset int)
begin
    select u.username, u.email
    from friends f
    join users u
    on f.friend_id = u.user_id
    where f.user_id = p_user_id
    and f.status = 'accepted'
    limit p_limit offset p_offset;
end $$
delimiter ;
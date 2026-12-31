create table gamer (
    id uuid primary key default gen_random_uuid(),
    pseudo varchar(30) not null,
    email varchar(254) not null,
    password_hash varchar(100) not null,
    console varchar(20) not null,
    city varchar(80) not null,
    bio varchar(500) not null default '',
    created_at timestamptz not null default now()
);
create unique index gamer_pseudo on gamer (lower(pseudo));
create unique index gamer_email on gamer (lower(email));
create index gamer_city on gamer (lower(city));

-- Le jeton lui-même n'est jamais gardé, seulement son empreinte.
create table session_token (
    token_hash char(64) primary key,
    gamer_id uuid not null references gamer (id) on delete cascade,
    expires_at timestamptz not null
);
create index session_token_gamer on session_token (gamer_id);

create table listing (
    id uuid primary key default gen_random_uuid(),
    owner_id uuid not null references gamer (id) on delete cascade,
    kind varchar(10) not null check (kind in ('SALE', 'RENTAL', 'EXCHANGE')),
    title varchar(100) not null,
    product_type varchar(30) not null,
    condition varchar(30) not null,
    console varchar(20) not null,
    price_cents integer check (price_cents between 0 and 500000),
    rental_from date,
    rental_to date,
    wanted varchar(100),
    photo bytea,
    created_at timestamptz not null default now(),
    check (kind = 'EXCHANGE' or price_cents is not null),
    check (kind <> 'RENTAL' or (rental_from is not null and rental_to >= rental_from))
);
create index listing_recent on listing (created_at desc);
create index listing_owner on listing (owner_id);

create table swipe (
    from_id uuid not null references gamer (id) on delete cascade,
    to_id uuid not null references gamer (id) on delete cascade,
    liked boolean not null,
    primary key (from_id, to_id),
    check (from_id <> to_id)
);

-- a_id < b_id : une paire de gamers n'a jamais deux matchs.
create table game_match (
    id uuid primary key default gen_random_uuid(),
    a_id uuid not null references gamer (id) on delete cascade,
    b_id uuid not null references gamer (id) on delete cascade,
    created_at timestamptz not null default now(),
    unique (a_id, b_id),
    check (a_id < b_id)
);
create index game_match_b on game_match (b_id);

create table message (
    id bigint generated always as identity primary key,
    match_id uuid not null references game_match (id) on delete cascade,
    sender_id uuid not null references gamer (id) on delete cascade,
    body varchar(2000) not null,
    created_at timestamptz not null default now()
);
create index message_match on message (match_id, id);

create table block (
    blocker_id uuid not null references gamer (id) on delete cascade,
    blocked_id uuid not null references gamer (id) on delete cascade,
    primary key (blocker_id, blocked_id)
);

create table report (
    id bigint generated always as identity primary key,
    reporter_id uuid references gamer (id) on delete set null,
    gamer_id uuid references gamer (id) on delete set null,
    listing_id uuid references listing (id) on delete set null,
    reason varchar(500) not null,
    created_at timestamptz not null default now()
);

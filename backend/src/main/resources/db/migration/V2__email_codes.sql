alter table gamer add column email_verified boolean not null default false;

-- Un seul code valable par compte et par usage ; seule son empreinte est gardée.
create table email_code (
    gamer_id uuid not null references gamer (id) on delete cascade,
    purpose varchar(10) not null check (purpose in ('VERIFY', 'RESET')),
    code_hash varchar(100) not null,
    attempts integer not null default 0,
    expires_at timestamptz not null,
    sent_at timestamptz not null default now(),
    sends integer not null default 1,
    first_sent_at timestamptz not null default now(),
    primary key (gamer_id, purpose)
);

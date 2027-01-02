-- Inscriptions à la bêta, envoyées par le formulaire du site. Ce ne sont pas des comptes.
create table beta_signup (
    id bigint generated always as identity primary key,
    pseudo varchar(40) not null,
    email varchar(254) not null,
    city varchar(40) not null,
    console varchar(40) not null,
    wants_iphone boolean not null,
    wants_exchange boolean not null,
    feedback varchar(600) not null,
    created_at timestamptz not null default now()
);
create unique index beta_signup_email on beta_signup (lower(email));

-- create table jogadores(
-- id serial primary key,
-- nick varchar(30) unique not null, 
-- email varchar(200) unique not null,
-- senha varchar(200) unique not null,
-- status varchar(200) not null,
-- criado_em timestamp default current_timestamp
-- );

-- create table modalidades(
-- id serial primary key,
-- nome varchar(200) not null,
-- categoria varchar(200) not null,
-- max_jogadores int not null
-- );

-- create table torneios(
-- id serial primary key,
-- modadelidade_id int references modalidades(id),
-- nome varchar(200) not null,
-- inicio_em timestamp default current_timestamp,
-- fim_em timestamp default current_timestamp
-- );

-- create table incricoes(
-- id serial primary key,
-- jogador_id int references jogadores(id),
-- torneio_id int references torneios(id),
-- inscrito_em timestamp default current_timestamp,
-- status varchar(200) not null
-- );

-- create table partidas(
-- id serial primary key,
-- torneio_id int references torneios(id),
-- jogador_id int references jogadores(id),
-- titulo varchar(30) not null,
-- agendada_para timestamp default current_timestamp,
-- status varchar(50) not null,
-- criada_em timestamp default current_timestamp
-- );

-- create table historico(
-- id serial primary key,
-- partida_id int references partidas(id),
-- evento varchar(200) not null,
-- registrado_em timestamp default current_timestamp 
-- );



-- insert into jogadores (nick, email, senha, status) values
-- ('ShadowFox',  'shadowfox@email.com',  'hash_senha_001', 'ativo'),
-- ('NightWolf',  'nightwolf@email.com',  'hash_senha_002', 'ativo'),
-- ('PixelQueen', 'pixelqueen@email.com', 'hash_senha_003', 'ativo'),
-- ('IronBlade',  'ironblade@email.com',  'hash_senha_004', 'suspenso'),
-- ('CyberLynx',  'cyberlynx@email.com',  'hash_senha_005', 'inativo');


-- insert into modalidades (nome, categoria, max_jogadores) values
-- ('League of Legends', 'MOBA',       10),
-- ('Counter-Strike 2',  'FPS',        10),
-- ('FIFA 25',           'Esporte',     2),
-- ('Street Fighter 6',  'Luta',        2),
-- ('Fortnite Duos',     'Battle Royale', 100);


-- insert into torneios (modadelidade_id, nome, inicio_em, fim_em) values
-- (1, 'Copa Ilha da Magia LoL',   '2026-12-05 14:00', '2026-12-07 22:00'),
-- (2, 'Open CS2 Verão',           '2026-12-12 15:00', '2026-12-14 21:00'),
-- (3, 'Liga FIFA Floripa',        '2026-12-19 10:00', '2026-12-20 18:00'),
-- (4, 'Desafio Street Fighter',   '2027-01-09 13:00', '2027-01-10 20:00'),
-- (5, 'Fortnite Cup Duplas',      '2027-01-16 16:00', '2027-01-17 23:00');


-- insert into incricoes (jogador_id, torneio_id, inscrito_em, status) values
-- (1, 1, '2026-11-20 10:00', 'confirmada'),
-- (2, 1, '2026-11-21 11:30', 'confirmada'),
-- (3, 2, '2026-11-22 09:15', 'pendente'),
-- (4, 3, '2026-11-23 16:45', 'cancelada'),
-- (5, 4, '2026-11-24 20:10', 'confirmada');


-- insert into partidas (torneio_id, jogador_id, titulo, agendada_para, status) values
-- (1, 1, 'Oitavas - Jogo 1',  '2026-12-05 14:00', 'agendada'),
-- (1, 2, 'Oitavas - Jogo 2',  '2026-12-05 16:00', 'agendada'),
-- (2, 3, 'Fase de Grupos A',  '2026-12-12 15:00', 'agendada'),
-- (3, 4, 'Rodada 1',          '2026-12-19 10:00', 'cancelada'),
-- (4, 5, 'Semifinal',         '2027-01-09 15:00', 'agendada');


-- insert into historico (partida_id, evento) values
-- (1, 'Partida criada'),
-- (1, 'Jogadores confirmados na sala'),
-- (2, 'Partida criada'),
-- (4, 'Partida cancelada por suspensão do jogador'),
-- (5, 'Partida reagendada');

-- create or replace view vw_painel_principal as
-- select
--     j.nick                  as nickname,
--     p.titulo                as titulo_partida,
--     m.categoria             as categoria_modalidade,
--     p.agendada_para         as data_partida,
--     p.status                as status_disputa
-- from partidas p
-- join jogadores   j on j.id = p.jogador_id
-- join torneios    t on t.id = p.torneio_id
-- join modalidades m on m.id = t.modadelidade_id;

-- create or replace function fn_buscar_jogadores()
-- returns table (
--     id        int,
--     nick      varchar,
--     email     varchar,
--     status    varchar,
--     criado_em timestamp
-- )
-- as $$
-- begin
--     return query
--     select j.id, j.nick, j.email, j.status, j.criado_em
--     from jogadores j
--     where j.nick  ilike '%' || p_termo || '%'
--        or j.email ilike '%' || p_termo || '%'
--     order by j.nick;
-- end;
-- $$ language plpgsql;

-- create or replace function fn_validar_partida()
-- returns trigger
-- as $$
-- declare
--     v_status varchar;
-- begin
--     if new.jogador_id is null then
--         raise exception 'A partida deve ser vinculada a um jogador.';
--     end if;

--     select status into v_status
--     from jogadores
--     where id = new.jogador_id;

--     if not found then
--         raise exception 'Jogador % não encontrado.', new.jogador_id;
--     end if;

--     if v_status <> 'ativo' then
--         raise exception 'Jogador % não está ativo (status atual: %). Partida não permitida.',
--                         new.jogador_id, v_status;
--     end if;

--     new.criada_em := current_timestamp;

--     return new;
-- end;
-- $$ language plpgsql;

-- create trigger trg_validar_partida
-- before insert on partidas
-- for each row
-- execute function fn_validar_partida();

-- create or replace function fn_log_partida_criada()
-- returns trigger
-- as $$
-- begin
--     insert into historico (partida_id, evento)
--     values (new.id, 'Partida criada: ' || new.titulo);
--     return new;
-- end;
-- $$ language plpgsql;

-- create trigger trg_log_partida_criada
-- after insert on partidas
-- for each row
-- execute function fn_log_partida_criada();

-- create or replace view vw_cronograma_partidas as
-- select
--     p.id                                        as partida_id,
--     p.titulo                                    as titulo_partida,
--     p.status                                    as status_partida,
--     p.agendada_para                             as data_agendada,
--     (p.agendada_para::date - current_date)      as dias_restantes,
--     j.nick                                      as nickname_jogador
-- from partidas p
-- join jogadores j on j.id = p.jogador_id
-- order by p.agendada_para asc;

 

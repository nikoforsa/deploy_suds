-- Table: public.targetsstatic

CREATE TABLE IF NOT EXISTS public.targetsstatic
(
    recordid bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    starttime timestamp without time zone NOT NULL,
    endtime timestamp without time zone,
    recordoffset bigint NOT NULL,
    mmsi integer NOT NULL,
    cargotype smallint,
    refpoint_a smallint,
    refpoint_b smallint,
    refpoint_c smallint,
    refpoint_d smallint,
    imo integer,
    name character varying COLLATE pg_catalog."default",
    callsign character varying COLLATE pg_catalog."default",
    CONSTRAINT "TargetsStatic_pkey" PRIMARY KEY (recordid),
    CONSTRAINT static_starttime_before_endtime CHECK (endtime IS NULL OR starttime <= endtime),
    CONSTRAINT refpoint_check CHECK (refpoint_a IS NULL and refpoint_b IS NULL and refpoint_c IS NULL and refpoint_d IS NULL OR refpoint_a IS NOT NULL and refpoint_b IS NOT NULL and refpoint_c IS NOT NULL and refpoint_d IS NOT NULL )
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.targetsstatic
    OWNER to uvtsadmin;

COMMENT ON TABLE public.targetsstatic
    IS 'Таблица для хранения статических (редко меняющихся) данных по цели ';

COMMENT ON COLUMN public.targetsstatic.recordid
    IS 'Идентификатор записи в этой таблице';

COMMENT ON COLUMN public.targetsstatic.starttime
    IS 'Время первого получения этих данных';

COMMENT ON COLUMN public.targetsstatic.endtime
    IS 'Время, до которого эти данные валидны';

COMMENT ON COLUMN public.targetsstatic.recordoffset
    IS 'Смещение в топике в кафке';

COMMENT ON COLUMN public.targetsstatic.mmsi
    IS 'Maritime Mobile Service Identity';

COMMENT ON COLUMN public.targetsstatic.cargotype
    IS 'Тип судна и тип груза';

COMMENT ON COLUMN public.targetsstatic.refpoint_a
    IS 'Опорная точка для сообщаемого местонахождения и размеры корабля (Бит 21 – Бит 29)';

COMMENT ON COLUMN public.targetsstatic.refpoint_b
    IS 'Опорная точка для сообщаемого местонахождения и размеры корабля (Бит 12 – Бит 20)';

COMMENT ON COLUMN public.targetsstatic.refpoint_c
    IS 'Опорная точка для сообщаемого местонахождения и размеры корабля (Бит 6 – Бит 11)';

COMMENT ON COLUMN public.targetsstatic.refpoint_d
    IS 'Опорная точка для сообщаемого местонахождения и размеры корабля (Бит 0 – Бит 5)';

COMMENT ON COLUMN public.targetsstatic.imo
    IS 'Уникальный идентификатор судна';

COMMENT ON COLUMN public.targetsstatic.name
    IS 'Название судна';

COMMENT ON COLUMN public.targetsstatic.callsign
    IS 'Позывной';

COMMENT ON CONSTRAINT static_starttime_before_endtime ON public.targetsstatic
    IS 'starttime должен быть не больше, чем endtime';
COMMENT ON CONSTRAINT refpoint_check ON public.targetsstatic
    IS 'Может либо вообще не быть данных, либо все - хоть и нули';
	
-- Table: public.targetsvoyage

CREATE TABLE IF NOT EXISTS public.targetsvoyage
(
    recordid bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    starttime timestamp without time zone NOT NULL,
    endtime timestamp without time zone,
    recordoffset bigint NOT NULL,
    mmsi int NOT NULL,
    etamonth smallint,
    etaday smallint,
    etahour smallint,
    etamin smallint,
    destination character varying COLLATE pg_catalog."default",
    draught double precision,
    CONSTRAINT "TargetsVoyage_pkey" PRIMARY KEY (recordid),
    CONSTRAINT voyage_starttime_before_endtime CHECK ((endtime IS NULL) OR (starttime <= endtime))
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.targetsvoyage
    OWNER to uvtsadmin;

COMMENT ON TABLE public.targetsvoyage
    IS 'Таблица для хранения данных о рейсах';

COMMENT ON COLUMN public.targetsvoyage.recordid
    IS 'Идентификатор записи в этой таблице';

COMMENT ON COLUMN public.targetsvoyage.starttime
    IS 'Время первого получения этих данных';

COMMENT ON COLUMN public.targetsvoyage.endtime
    IS 'Время, до которого эти данные валидны';

COMMENT ON COLUMN public.targetsvoyage.recordoffset
    IS 'Смещение в топике в кафке';

COMMENT ON COLUMN public.targetsvoyage.etamonth
    IS 'Estimated time of arrival (Бит 16 – Бит 19)';

COMMENT ON COLUMN public.targetsvoyage.etaday
    IS 'Estimated time of arrival (Бит 11 – Бит 15)';

COMMENT ON COLUMN public.targetsvoyage.etahour
    IS 'Estimated time of arrival (Бит 6 – Бит 10)';

COMMENT ON COLUMN public.targetsvoyage.etamin
    IS 'Estimated time of arrival (Бит 0 – Бит 5)';

COMMENT ON COLUMN public.targetsvoyage.destination
    IS 'Пункт назначения';

COMMENT ON COLUMN public.targetsvoyage.draught
    IS 'Максимальная статическая осадка';

COMMENT ON CONSTRAINT voyage_starttime_before_endtime ON public.targetsvoyage
    IS 'starttime должен быть не больше, чем endtime';

CREATE TABLE IF NOT EXISTS public.lost_targets
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    id numeric NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    lat double precision NOT NULL,
    lon double precision NOT NULL,
    speed double precision NOT NULL,
    course double precision NOT NULL,
    mmsi integer,
    source integer NOT NULL,
    remote_id numeric,
    CONSTRAINT lost_targets_pkey PRIMARY KEY (record_id),
    CONSTRAINT lost_target_begin_before_end CHECK (begin_time <= end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.lost_targets
    OWNER to uvtsadmin;

COMMENT ON TABLE public.lost_targets
    IS 'Таблица потерянных целей -  наиболее полные данные о цели,
симулированные - без mmsi, а активные - без положения и характеристик движения ';

COMMENT ON COLUMN public.lost_targets.record_id
    IS 'Идентификатор записи в этой таблице';

COMMENT ON COLUMN public.lost_targets.id
    IS 'Идентификатор цели от интегратора';

COMMENT ON COLUMN public.lost_targets.begin_time
    IS 'Время начала жизни этой записи, хотя это же потерянная цель...';

COMMENT ON COLUMN public.lost_targets.end_time
    IS 'Время окончания жизни этой записи';

COMMENT ON COLUMN public.lost_targets.lat
    IS 'Широта, данным взяться неоткуда - так что это сохраняется тут';

COMMENT ON COLUMN public.lost_targets.lon
    IS 'Долгота, данным взяться неоткуда - так что это сохраняется тут';

COMMENT ON COLUMN public.lost_targets.speed
    IS 'Скорость цели, перед пропажей';

COMMENT ON COLUMN public.lost_targets.course
    IS 'Курс цели, перед пропажей';

COMMENT ON COLUMN public.lost_targets.mmsi
    IS 'mmsi цели, по нему статику можно цеплять, у симулированных такой роскоши нет';

COMMENT ON COLUMN public.lost_targets.source
    IS 'Источник данных -  как в протоколе 
0 AIS
1 Radar
2 AIS + Radar
20 Другое';

COMMENT ON CONSTRAINT lost_target_begin_before_end ON public.lost_targets
    IS '"begin before end" Что, в общем-то, логично ';
	
CREATE TABLE IF NOT EXISTS public.simulated_targets
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    id numeric NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    lat double precision NOT NULL,
    lon double precision NOT NULL,
    speed double precision NOT NULL,
    course double precision NOT NULL,
    mmsi integer,
    CONSTRAINT simulated_targets_pkey PRIMARY KEY (record_id),
    CONSTRAINT simulated_target_begin_before_end CHECK (begin_time <= end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.simulated_targets
    OWNER to uvtsadmin;

COMMENT ON TABLE public.simulated_targets
    IS 'Таблица потерянных целей -  наиболее полные данные о цели,
симулированные - без mmsi, а активные - без положения и характеристик движения ';

COMMENT ON CONSTRAINT simulated_target_begin_before_end ON public.simulated_targets
    IS '"begin before end" - что всё ещё логично';

CREATE TABLE IF NOT EXISTS public.active_targets
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    id numeric NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    remote_id numeric,
    CONSTRAINT active_targets_pkey PRIMARY KEY (record_id),
    CONSTRAINT active_target_begin_before_end CHECK (begin_time <= end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.active_targets
    OWNER to uvtsadmin;

COMMENT ON TABLE public.active_targets
    IS 'Таблица активных целей - без положения и характеристик движения';

COMMENT ON CONSTRAINT active_target_begin_before_end ON public.active_targets
    IS '"begin before end" Что, в общем-то, логично ';

COMMENT ON COLUMN public.lost_targets.record_id
    IS 'Идентификатор записи в этой таблице';
COMMENT ON COLUMN public.simulated_targets.record_id
    IS 'Идентификатор записи в этой таблице';
COMMENT ON COLUMN public.active_targets.record_id
    IS 'Идентификатор записи в этой таблице';

COMMENT ON COLUMN public.lost_targets.id
    IS 'Идентификатор цели от интегратора';
COMMENT ON COLUMN public.simulated_targets.id
    IS 'Идентификатор цели от интегратора';
COMMENT ON COLUMN public.active_targets.id
    IS 'Идентификатор цели от интегратора';

COMMENT ON COLUMN public.lost_targets.begin_time
    IS 'Время начала жизни этой записи, хотя это же потерянная цель...';
COMMENT ON COLUMN public.simulated_targets.begin_time
    IS 'Время начала жизни этой записи';
COMMENT ON COLUMN public.active_targets.begin_time
    IS 'Время начала жизни этой записи';

COMMENT ON COLUMN public.lost_targets.end_time
    IS 'Время окончания жизни этой записи';
COMMENT ON COLUMN public.simulated_targets.end_time
    IS 'Время удаления цели - прекращения симуляции';
COMMENT ON COLUMN public.active_targets.end_time
    IS 'Время окончания жизни этой записи, может быть это начало жизни потеряннной цели...';

COMMENT ON COLUMN public.lost_targets.lat
    IS 'Широта, данным взяться неоткуда - так что это сохраняется тут';
COMMENT ON COLUMN public.simulated_targets.lat
    IS 'Широта, данным взяться неоткуда - так что это хранится и тут';

COMMENT ON COLUMN public.lost_targets.lon
    IS 'Долгота, данным взяться неоткуда - так что это сохраняется тут';
COMMENT ON COLUMN public.simulated_targets.lon
    IS 'Долгота, данным взяться неоткуда - так что это хранится и тут';

COMMENT ON COLUMN public.lost_targets.speed
    IS 'Скорость цели, перед пропажей';
COMMENT ON COLUMN public.simulated_targets.speed
    IS 'Скорость цели - до конца';

COMMENT ON COLUMN public.lost_targets.course
    IS 'Курс цели, перед пропажей';
COMMENT ON COLUMN public.simulated_targets.course
    IS 'Курс цели - до конца';

COMMENT ON COLUMN public.lost_targets.mmsi
    IS 'mmsi цели, по нему статику можно цеплять, у симулированных такой роскоши нет, и у радарных целей';


-- targetstime -> active_targets ...: 
/*
INSERT INTO active_targets ( id, begin_time, end_time)
SELECT integratorid, activationtime, droptime
FROM targetstime;
*/


-- Table: public.identification_sources

-- DROP TABLE IF EXISTS public.identification_sources;

CREATE TABLE IF NOT EXISTS public.identification_sources
(
    id integer NOT NULL GENERATED BY DEFAULT AS IDENTITY ( INCREMENT 1 START 3 MINVALUE 0 MAXVALUE 2147483647 CACHE 1 ),
    type integer NOT NULL,
    source_name character varying(23) COLLATE pg_catalog."default" NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    CONSTRAINT identification_sources_pkey PRIMARY KEY (id),
    CONSTRAINT source_once UNIQUE (source_name),
    CONSTRAINT id_from_0_to_2_not_expire CHECK (id > 2 OR end_time IS NULL),
    CONSTRAINT source_begin_before_end CHECK (begin_time <= end_time),
    CONSTRAINT type_from_0_to_2 CHECK (type >= 0 AND type < 3)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.identification_sources
    OWNER to uvtsadmin;

COMMENT ON TABLE public.identification_sources
    IS 'Источники идентификации,
бывают 3 типов: сенсор, база данных, оператор. По идее оператор - всегда один, сенсоров может быть и больше, а баз совсем без ограничений. Источники не меняются. Помимо идентификатора у них есть имя и тип.';

COMMENT ON COLUMN public.identification_sources.type
    IS 'Тип 0, 1 или 2. Sensor, Database и Operator соответственно.';

COMMENT ON COLUMN public.identification_sources.source_name
    IS 'Имя источника. Пока не решено что будет с переводами.';

COMMENT ON COLUMN public.identification_sources.begin_time
    IS 'Время начала действия источника ';

COMMENT ON COLUMN public.identification_sources.end_time
    IS 'Время окончания действия источника, правда протокол не предполагает нотификации об этом - т.е. без проигрывания. Пока.';

COMMENT ON CONSTRAINT source_once ON public.identification_sources
    IS 'У источника имя - уникально';

COMMENT ON CONSTRAINT id_from_0_to_2_not_expire ON public.identification_sources
    IS 'С 0 по 2 источник (предустановленный), не может быть просрочен';
    
COMMENT ON CONSTRAINT type_from_0_to_2 ON public.identification_sources
    IS 'Тип - от 0 до 2, иного пока не дано';

-- Table: public.identification_attributes

-- DROP TABLE IF EXISTS public.identification_attributes;

CREATE TABLE IF NOT EXISTS public.identification_attributes
(
    id integer NOT NULL GENERATED BY DEFAULT AS IDENTITY ( INCREMENT 1 START 100 MINVALUE 0 MAXVALUE 2147483647 CACHE 1 ),
    name character varying(30) COLLATE pg_catalog."default" NOT NULL,
    description character varying(100) COLLATE pg_catalog."default",
    data_type integer NOT NULL,
    precision integer,
    length integer,
    meta_type jsonb,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    CONSTRAINT identification_attributes_pkey PRIMARY KEY (id),
    -- CONSTRAINT attributes_once UNIQUE name,
    CONSTRAINT data_type_from_1_to_4 CHECK (data_type > 0 AND data_type < 5),
    CONSTRAINT id_from_0_to_99_not_expire CHECK (id > 99 OR end_time IS NULL),
    CONSTRAINT attributes_begin_before_end CHECK (begin_time <= end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.identification_attributes
    OWNER to uvtsadmin;

COMMENT ON TABLE public.identification_attributes
    IS 'Набор полей для идентификации целей, каждая имеет свой срок жизни.
Кроме предустановленных. Сейчас нет решения как прописывать поставляемые данные для атрибутов добавленных позже, но это задел на будущее.';

COMMENT ON COLUMN public.identification_attributes.id
    IS 'Идентификатор атрибута, скорее всего будет начинаться с 100 для новых. И до 100 для предустановленных.';

COMMENT ON COLUMN public.identification_attributes.name
    IS 'Имя атрибута. Пока не понятно как с переводом быть.';

COMMENT ON COLUMN public.identification_attributes.description
    IS 'Описание. Для чего? Как пользовать?';

COMMENT ON COLUMN public.identification_attributes.data_type
    IS 'Тип данных значений для этого атрибута.
String = 1, Integer = 2, Double = 3, Bool = 4.
По факту пока строка до 100 символов включительно. Integer  - int64, Double и bool - просто double и bool.';

COMMENT ON COLUMN public.identification_attributes.precision
    IS 'Возможно, здесь будут сохранен precision представления этого атрибута';

COMMENT ON COLUMN public.identification_attributes.length
    IS 'Возможно, здесь будут сохранен length представления этого атрибута';

COMMENT ON COLUMN public.identification_attributes.meta_type
    IS 'Возможно, здесь будут сохранены свойства для представления этого атрибута';

COMMENT ON COLUMN public.identification_attributes.begin_time
    IS 'Время начала жизни этого типа атрибута';

COMMENT ON COLUMN public.identification_attributes.end_time
    IS 'Время окончания жизни этого типа атрибута';
	
	
/* DATA: public.identification_attributes */
/*  - predefined attributes*/

INSERT INTO public.identification_attributes(id, name, description, data_type, meta_type, begin_time)
  VALUES (0, 'Comment', 'Комментарий', 1, NULL, '2023-12-31 21:00:00.000000');

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (1, 'Name', 'Имя', 1, 100, NULL, '2023-12-31 21:00:00.000000');

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (2, 'MMSI', 'MMSI', 2, 9, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (3, 'IMO', 'IMO', 2, 9, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (4, 'Callsign', 'Позывной', 1, 30, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (5, 'Flag', 'Флаг', 1, 30, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (6, 'Vessel type', 'Тип судна', 1, 30, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, precision, meta_type, begin_time)
  VALUES (7, 'Lenght', 'Длина', 3, 2, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, precision, meta_type, begin_time)
  VALUES (8, 'Width', 'Ширина', 3, 2, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, precision, meta_type, begin_time)
  VALUES (9, 'Draught', 'Осадка', 3, 2, NULL, '2023-12-31 21:00:00.000000');  

INSERT INTO public.identification_attributes(id, name, description, data_type, length, meta_type, begin_time)
  VALUES (10, 'Class', 'Класс', 1, 30, NULL, '2023-12-31 21:00:00.000000');  

/* Deny to insret new predefined identification_attributes with id < 100, id - AutoIncrement */
ALTER TABLE IF EXISTS public.identification_attributes
  ALTER COLUMN id SET GENERATED ALWAYS;

-- Table: public.target_identification_attributes

-- DROP TABLE IF EXISTS public.target_identification_attributes;

CREATE TABLE IF NOT EXISTS public.target_identification_attributes
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    target_id numeric NOT NULL,
    attribute_id integer NOT NULL,
    source_id integer NOT NULL,
    dblink_id uuid NULL,
    value character varying(100) COLLATE pg_catalog."default",
    begin_time timestamp without time zone NOT NULL,
    begin_actor_id integer,
    end_time timestamp without time zone,
    end_actor_id integer,
    CONSTRAINT target_identification_attributes_pkey PRIMARY KEY (record_id),
    CONSTRAINT target_identification_attribute FOREIGN KEY (attribute_id)
        REFERENCES public.identification_attributes (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT target_identification_attributes_begin_before_end CHECK (begin_time <= end_time)

)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.target_identification_attributes
    OWNER to uvtsadmin;

COMMENT ON TABLE public.target_identification_attributes
    IS 'Атрибуты целей. Вся история всех значений.';

COMMENT ON COLUMN public.target_identification_attributes.record_id
    IS 'Просто номер записи';

COMMENT ON COLUMN public.target_identification_attributes.target_id
    IS 'Идентификатор цели.';

COMMENT ON COLUMN public.target_identification_attributes.attribute_id
    IS 'Идентификатор атрибута. Из таблицы identification_attributes.';

COMMENT ON COLUMN public.target_identification_attributes.source_id
    IS 'Источник атрибута. Из таблицы target_identification_sources.';
	
COMMENT ON COLUMN public.target_identification_attributes.dblink_id
    IS 'Идентификатор ссылки атрибута на атрибут из запись таблицы vessels.';

COMMENT ON COLUMN public.target_identification_attributes.value
    IS 'Значение атрибута. Всё сохраняется как строка. Но при чтении может быть вычитано как прописано у атрибута. Если не подправлять...';

COMMENT ON COLUMN public.target_identification_attributes.begin_time
    IS 'Время появления этого значения у атрибута.';

COMMENT ON COLUMN public.target_identification_attributes.begin_actor_id
    IS 'Актор привязавший атрибут к записи в бд';

COMMENT ON COLUMN public.target_identification_attributes.end_time
    IS 'Время окончания действия этого значения у атрибута.';

COMMENT ON COLUMN public.target_identification_attributes.end_actor_id
    IS 'Актор отвязавший атрибут от бд';

-- Table: public.target_identification_sources

-- DROP TABLE IF EXISTS public.target_identification_sources;

CREATE TABLE IF NOT EXISTS public.target_identification_sources
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    target_id numeric NOT NULL,
    attribute_id integer NOT NULL,
    source_id integer NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    dblink_id uuid NULL, 
    CONSTRAINT target_identification_sources_pkey PRIMARY KEY (record_id),
    CONSTRAINT target_identification_attribute FOREIGN KEY (attribute_id)
        REFERENCES public.identification_attributes (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT target_identification_source FOREIGN KEY (source_id)
        REFERENCES public.identification_sources (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
        NOT VALID,
    CONSTRAINT target_identification_sources_begin_before_end CHECK (begin_time <= end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.target_identification_sources
    OWNER to uvtsadmin;

COMMENT ON TABLE public.target_identification_sources
    IS 'Источники идентификационных данных по полям (атрибутам) для цели. ';

COMMENT ON COLUMN public.target_identification_sources.record_id
    IS 'Номер записи';

COMMENT ON COLUMN public.target_identification_sources.target_id
    IS 'Идентификатор цели.';

COMMENT ON COLUMN public.target_identification_sources.attribute_id
    IS 'Идентификатор атрибута. Из таблицы identification_attributes.';

COMMENT ON COLUMN public.target_identification_sources.source_id
    IS 'Идентификатор источника. Из таблицы источников';

COMMENT ON COLUMN public.target_identification_sources.begin_time
    IS 'Время появления этого источника для этого атрибута этой цели.';

COMMENT ON COLUMN public.target_identification_sources.end_time
    IS 'Время окончания актуальности этой записи.';

COMMENT ON COLUMN public.target_identification_sources.dblink_id
    IS 'Идентификатор ссылки атрибута на атрибут из запись таблицы vessels.';

-- Table: public.target_modes

-- DROP TABLE IF EXISTS public.target_modes;

CREATE TABLE IF NOT EXISTS public.target_modes
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    target_id numeric NOT NULL,
    mode_id smallint NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    anchor_lat double precision,
    anchor_lon double precision,
    anchor_drift smallint,
    route_id uuid,
    begin_actor_id integer,
    end_actor_id integer,
    CONSTRAINT target_modes_pkey PRIMARY KEY (record_id),
    CONSTRAINT target_mode_begin_before_end CHECK (begin_time <= end_time),
    CONSTRAINT mode_id_from_supported_set CHECK (mode_id > 0 AND mode_id <= 2) NOT VALID,
    CONSTRAINT mode_id_with_its_dataset CHECK ((mode_id <> 1 OR anchor_lat IS NOT NULL AND anchor_lon IS NOT NULL AND anchor_lat IS NOT NULL AND anchor_drift IS NOT NULL) AND (mode_id <> 2 OR route_id IS NOT NULL)) NOT VALID,
    CONSTRAINT anchor_drift_less_10000 CHECK (anchor_drift >= 0 AND anchor_drift <= 10000) NOT VALID
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.target_modes
    OWNER to uvtsadmin;

COMMENT ON TABLE public.target_modes
    IS 'Таблица состояний режима (движения) целей с аттрибутами характерными для режима движения';

COMMENT ON COLUMN public.target_modes.record_id
    IS 'Идентификатор записи в этой таблице';

COMMENT ON COLUMN public.target_modes.target_id
    IS 'Идентификатор цели от интегратора или потерянной или имитируемой цели';

COMMENT ON COLUMN public.target_modes.mode_id
    IS 'Идентификатор режима, 1 - якорный режим, отсутствие данных свободный, 2 - на маршруте.';

COMMENT ON COLUMN public.target_modes.begin_time
    IS 'Время начала жизни этой записи';

COMMENT ON COLUMN public.target_modes.end_time
    IS 'Время действия режима (любого кроме свободного)';

COMMENT ON COLUMN public.target_modes.anchor_lat
    IS 'Широта якорной позиции для якорного режима движения (в градусах)';

COMMENT ON COLUMN public.target_modes.anchor_lon
    IS 'Долгота  якорной позиции для якорного режима движения (в градусах)';

COMMENT ON COLUMN public.target_modes.anchor_drift
    IS 'Допустимый снос для якорного режима движения (в метрах)';

COMMENT ON COLUMN public.target_modes.begin_actor_id
    IS 'Идентификатор пользователя установившего режим';

COMMENT ON COLUMN public.target_modes.end_actor_id
    IS 'Идентификатор пользователя снявшего режим';

COMMENT ON CONSTRAINT target_mode_begin_before_end ON public.target_modes
    IS '"begin before end" Что, в общем-то, логично ';
COMMENT ON CONSTRAINT mode_id_from_supported_set ON public.target_modes
    IS 'mode_id должен быть из оперделенного набора значений... Пока это 1 и 2.';
COMMENT ON CONSTRAINT mode_id_with_its_dataset ON public.target_modes
    IS 'если режим якорный - то все якорные параметры должны быть указаны..., если маршрутный - то идентификатор маршрута';
COMMENT ON CONSTRAINT anchor_drift_less_10000 ON public.target_modes
    IS 'от 0 до 10''000 метров включительно';
COMMENT ON CONSTRAINT target_mode_begin_before_end ON public.target_modes
    IS '"begin before end" Что, в общем-то, логично ';   

CREATE EXTENSION IF NOT EXISTS "uuid-ossp"
    SCHEMA public
    VERSION "1.1";

CREATE TABLE IF NOT EXISTS public.vessel
(
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    name character varying,
    nameen character varying,
    registrationnumber character varying,
    idvesseltype uuid,
    alpha2country character varying(2),
    idport uuid,
    dangerouscargoes boolean,
    supplyvessel boolean,
    imo integer,
    mmsi integer,
    callsign character varying(10),
    buildyear integer,
    alpha2countrybuild character varying(2),
    aissize_a integer,
    aissize_b integer,
    aissize_c integer,
    aissize_d integer,
    length numeric(6,2),
    width numeric(6,2),
    heightboard numeric(4,2),
    heightfull numeric(4,2),
    draught numeric(4,2),
    depth numeric(4,2),
    crew integer,
    passengers integer,
    deadweight numeric(9,2),
    grosstonnage numeric(9,2),
    nettonnage numeric(9,2),
    enginepower numeric(9,2),
    speedfull numeric(5,2),
    speedice numeric(5,2),
    comment character varying,
    datereg timestamp with time zone NOT NULL DEFAULT now(),
    datedel timestamp with time zone,
    isrepl boolean DEFAULT true,
    idcompanyshipowner uuid,
    idcompanyagent uuid,
    dateupd timestamp with time zone NOT NULL DEFAULT now(),
    idplan integer,
    CONSTRAINT vessel_pkey PRIMARY KEY (id)
);

COMMENT ON TABLE public.vessel
    IS 'Суда';

COMMENT ON COLUMN public.vessel.name
    IS 'Наименование судна';

COMMENT ON COLUMN public.vessel.nameen
    IS 'Наименование судна (eng)';

COMMENT ON COLUMN public.vessel.registrationnumber
    IS 'Регистрационный номер';

COMMENT ON COLUMN public.vessel.idvesseltype
    IS 'Тип судна (vesseltype.id)';

COMMENT ON COLUMN public.vessel.alpha2country
    IS 'Флаг/страна судна (country.alpha2)';

COMMENT ON COLUMN public.vessel.idport
    IS 'Порт приписки';

COMMENT ON COLUMN public.vessel.dangerouscargoes
    IS 'Опасный груз  Да/Нет';

COMMENT ON COLUMN public.vessel.supplyvessel
    IS 'Судно обеспечения  Да/Нет';

COMMENT ON COLUMN public.vessel.imo
    IS 'IMO';

COMMENT ON COLUMN public.vessel.mmsi
    IS 'MMSI';

COMMENT ON COLUMN public.vessel.callsign
    IS 'Позывной';

COMMENT ON COLUMN public.vessel.buildyear
    IS 'Год постройки';

COMMENT ON COLUMN public.vessel.alpha2countrybuild
    IS 'Страна постройки';

COMMENT ON COLUMN public.vessel.aissize_a
    IS 'Размер по АИС (м), A+B - длина судна';

COMMENT ON COLUMN public.vessel.aissize_b
    IS 'Размер по АИС (м), A+B - длина судна';

COMMENT ON COLUMN public.vessel.aissize_c
    IS 'Размер по АИС (м), C+D - ширина судна';

COMMENT ON COLUMN public.vessel.aissize_d
    IS 'Размер по АИС (м), C+D - ширина судна';

COMMENT ON COLUMN public.vessel.length
    IS 'Длина, м.';

COMMENT ON COLUMN public.vessel.width
    IS 'Ширина, м.';

COMMENT ON COLUMN public.vessel.heightboard
    IS 'Высота борта, м.';

COMMENT ON COLUMN public.vessel.heightfull
    IS 'Высота от киля до клотика м.';

COMMENT ON COLUMN public.vessel.draught
    IS 'Конструктивная осадка, м.';

COMMENT ON COLUMN public.vessel.depth
    IS 'Глубина  Глубина, м.';

COMMENT ON COLUMN public.vessel.crew
    IS 'Экипаж';

COMMENT ON COLUMN public.vessel.passengers
    IS 'Пассажиры';

COMMENT ON COLUMN public.vessel.deadweight
    IS 'Полная грузоподъемность, т.';

COMMENT ON COLUMN public.vessel.grosstonnage
    IS 'GRT - валовая вместимость';

COMMENT ON COLUMN public.vessel.nettonnage
    IS 'NRT - чистая вместимость';

COMMENT ON COLUMN public.vessel.enginepower
    IS 'Мощность двигателя, кВт';

COMMENT ON COLUMN public.vessel.speedfull
    IS 'Полная скорость, уз.';

COMMENT ON COLUMN public.vessel.speedice
    IS 'Ледовая скорость, уз.';

COMMENT ON COLUMN public.vessel.comment
    IS 'Комментарий по судну';

COMMENT ON COLUMN public.vessel.datereg
    IS 'Дата/время создания';

COMMENT ON COLUMN public.vessel.datedel
    IS 'Дата/время лог. удаления';

COMMENT ON COLUMN public.vessel.idcompanyshipowner
    IS 'Судовладелец (company.id)';

COMMENT ON COLUMN public.vessel.idcompanyagent
    IS 'Агент (company.id)';

COMMENT ON COLUMN public.vessel.dateupd
    IS 'Дата/время изменения';

	
	
CREATE TABLE IF NOT EXISTS public.vesseltype
(
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    name character varying COLLATE pg_catalog."default" NOT NULL,
    datereg timestamp with time zone NOT NULL DEFAULT now(),
    datedel timestamp with time zone,
    dateupd timestamp with time zone NOT NULL DEFAULT now(),
    idplan integer,
    CONSTRAINT vesseltype_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.vesseltypeais(
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying NOT NULL,
    number integer NOT NULL,
    idvesseltype uuid,
    datereg timestamp with time zone DEFAULT now() NOT NULL,
    datedel timestamp with time zone,
CONSTRAINT vesseltypeais_pkey PRIMARY KEY (id)
);

DROP VIEW IF EXISTS public.vessel_;

CREATE OR REPLACE VIEW public.vessel_
 AS
 SELECT vessel.id,
    vessel.name,
    vessel.nameen,
    vesseltype.name AS vesseltype,
    vessel.imo,
    vessel.mmsi,
    vessel.callsign,
    vessel.length,
    vessel.width,
    vessel.draught
   FROM vessel
     LEFT JOIN vesseltype ON vessel.idvesseltype = vesseltype.id;

CREATE OR REPLACE FUNCTION public.repl_vesselonconflict()
    RETURNS trigger
    LANGUAGE 'plpgsql'
    COST 1000
    VOLATILE NOT LEAKPROOF
AS $BODY$
DECLARE 
  v_vessel_id uuid = NULL;
BEGIN
	raise notice 'Start function repl_vesselonconflict()!';
	
	
	IF TG_OP='INSERT' THEN
		SELECT id INTO v_vessel_id FROM public.vessel where id=NEW.id;
		
		IF NOT FOUND THEN
			
			return NEW;
			
		ELSE
		
			UPDATE public.vessel
			SET name=NEW.name, nameen=NEW.nameen, registrationnumber=NEW.registrationnumber, idvesseltype=NEW.idvesseltype, 
			alpha2country=NEW.alpha2country, idport=NEW.idport, dangerouscargoes=NEW.dangerouscargoes, supplyvessel=NEW.supplyvessel,
			imo=NEW.imo, mmsi=NEW.mmsi, callsign=NEW.callsign, buildyear=NEW.buildyear, alpha2countrybuild=NEW.alpha2countrybuild,
			aissize_a=NEW.aissize_a, aissize_b=NEW.aissize_b, aissize_c=NEW.aissize_c, aissize_d=NEW.aissize_d, 
			"length"=NEW."length", width=NEW.width, heightboard=NEW.heightboard, heightfull=NEW.heightfull,
			draught=NEW.draught, "depth"=NEW."depth", crew=NEW.crew, passengers=NEW.passengers,
			deadweight=NEW.deadweight, grosstonnage=NEW.grosstonnage, nettonnage=NEW.nettonnage,
			enginepower=NEW.enginepower, speedfull=NEW.speedfull, speedice=NEW.speedice, "comment"=NEW."comment",
			datereg=NEW.datereg, datedel=NEW.datedel, isrepl=NEW.isrepl , idcompanyshipowner=NEW.idcompanyshipowner, 
			idcompanyagent=NEW.idcompanyagent, dateupd=NEW.dateupd, idplan=NEW.idplan
			WHERE id = NEW.id;
			
			return NULL;
			
		END IF;
		
	ELSEIF TG_OP='UPDATE' THEN
		
		NEW.datereg=OlD.datereg;
		NEW.dateupd=OLD.dateupd;
		
		IF OLD.datedel IS NOT NULL AND NEW.datedel IS NOT NULL THEN
			NEW.datedel=OLD.datedel;
		END IF;
		
		IF cast(NEW.* as text) = cast(OLD.* as text) THEN					
			-- Если данные не меняются, отменить update, остановить репликацию.
			return NULL;
			
		ELSE
			/*Если произойдет остановка сервера и будет несколько update, то они будут крутиться по циклу,
			  чтобы остановить, нужно передавать update с NEW.isrepl=FALSE, так сервер поймет что этот update не учавствует в репликации*/
			IF NEW.isrepl=FALSE THEN
				return NULL;
			END IF;
		
			NEW.isrepl=FALSE;
		
			return NEW;
		END IF;
	END IF;
  
  raise notice 'Finish function repl_vesselonconflict()';   
END;
$BODY$;


DO $$
BEGIN
	IF NOT EXISTS (SELECT 1 FROM pg_trigger JOIN pg_class ON pg_trigger.tgrelid = pg_class.oid WHERE pg_trigger.tgname = '_bef_ins_upd_vessel' AND pg_class.relname = 'vessel') THEN

		CREATE TRIGGER _bef_ins_upd_vessel
			BEFORE INSERT OR UPDATE 
			ON public.vessel
			FOR EACH ROW
			EXECUTE FUNCTION public.repl_vesselonconflict();

		ALTER TABLE public.vessel
			ENABLE REPLICA TRIGGER _bef_ins_upd_vessel;
	
	END IF;
END;
$$;	

----------------------------------------vessel----------------------------------------	

--Триггер разрешения конфликтов репликации

CREATE OR REPLACE FUNCTION public.take_isrepl_true_vessel()
    RETURNS trigger
    LANGUAGE 'plpgsql'
    COST 1000
    VOLATILE NOT LEAKPROOF
AS $BODY$
DECLARE 
  v_vessel_id uuid = NULL;
BEGIN
	NEW.isrepl=TRUE;
	
	return NEW;
END;
$BODY$;	


DO $$
BEGIN
	IF NOT EXISTS (SELECT 1 FROM pg_trigger JOIN pg_class ON pg_trigger.tgrelid = pg_class.oid WHERE pg_trigger.tgname = '_bef_ins_upd_vessel_isrepl' AND pg_class.relname = 'vessel') THEN

		CREATE TRIGGER _bef_ins_upd_vessel_isrepl
			BEFORE INSERT OR UPDATE 
			ON public.vessel
			FOR EACH ROW
			EXECUTE FUNCTION public.take_isrepl_true_vessel();
	
	END IF;
END;
$$;	


----------------------------------------vesseltype----------------------------------------	

	
CREATE OR REPLACE FUNCTION public.repl_vesseltypeonconflict()
    RETURNS trigger
    LANGUAGE 'plpgsql'
    COST 1000
    VOLATILE NOT LEAKPROOF
AS $BODY$
declare 
  v_vesseltype_id uuid = null;
begin
  -- VPI: процедура разрешения конфликтов в vesseltype
  raise notice 'repl_onconflict start';
  -- check vesseltype exists
  select id into v_vesseltype_id from public.vesseltype where id=NEW.id;
	
  if NOT FOUND then
    return NEW;
  ELSE
    UPDATE public.vesseltype
      set name=NEW.name,datereg=NEW.datereg,datedel=NEW.datedel,idplan=NEW.idplan,dateupd=NEW.dateupd
    where id = NEW.id;
    return null;
  END IF;

  raise notice 'repl_onconflict finished';   
end;
$BODY$;


DROP TRIGGER IF EXISTS "_bef_ins_vesseltype" on vesseltype;

CREATE TRIGGER _bef_ins_vesseltype
    BEFORE INSERT
    ON public.vesseltype
    FOR EACH ROW
    EXECUTE FUNCTION public.repl_vesseltypeonconflict();

ALTER TABLE public.vesseltype
    ENABLE REPLICA TRIGGER _bef_ins_vesseltype;
	
	
--Создание триггер для передачи из таблицы targetsstatic в vessel

CREATE OR REPLACE FUNCTION public.copy_targetsstatic_for_vessel()
  RETURNS trigger AS
$BODY$
declare 
  v_row_count integer;
  v_query character varying;
begin
  -- Передача данных из targetsstatic в vessel     
    
    --подсчет количества c заданным mmsi
    v_row_count:=(SELECT count(*) FROM vessel where mmsi=NEW.mmsi AND datedel IS NULL);
    
    --если нет mmsi в vessel
    if v_row_count=0 then
		IF(NEW.name IS NOT NULL) THEN
        	raise notice 'insert';
        	v_query:=format('insert into vessel (name,imo,mmsi,callsign,aissize_a,aissize_b,aissize_c,
        	aissize_d, datereg,datedel,isrepl,idvesseltype,nameen,length,width)
        	values(%9$L,%8$L,%3$L,%10$L,%4$L,%5$L,%6$L,%7$L,%1$L,%2$L,false,(select idvesseltype from vesseltypeais where "number"=%11$L),%9$L,%12$L,%13$L) 
                               	returning id'
                               	,NEW.starttime,NEW.endtime,NEW.mmsi, NEW.refpoint_a, NEW.refpoint_b --5
                                 	,NEW.refpoint_c, NEW.refpoint_d, NEW.imo, NEW.name, NEW.callsign
                               	,NEW.cargotype,(NEW.refpoint_a+NEW.refpoint_b),(NEW.refpoint_c+NEW.refpoint_d)
                             	) ;
        	EXECUTE (v_query);
		END IF;	
    end if;
  return new;
end;
$BODY$
  LANGUAGE plpgsql VOLATILE
  COST 1000;
 
DROP TRIGGER IF EXISTS _aft_ins_targetsstatic_to_siport ON public.targetsstatic; 
 
CREATE TRIGGER _aft_ins_targetsstatic_to_siport
  AFTER INSERT
  ON public.targetsstatic
  FOR EACH ROW
  EXECUTE PROCEDURE public.copy_targetsstatic_for_vessel();
  
  
DO $$
DECLARE
BEGIN
	IF (SELECT COUNT(*) FROM public.vesseltypeais)=0 THEN
		--Заполнение таблицы vesseltypeais
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('6931a70f-0e5e-4b28-9e62-881af3c7d792', 'Зарезервировано', 10, NULL, '2024-03-04 16:53:40.869093+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('c85751c1-0fba-490f-86d9-ff3d265bf6d4', 'Зарезервировано', 11, NULL, '2024-03-04 16:53:48.097089+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ba80011a-139a-4b70-90f8-0de16d903cb8', 'Зарезервировано', 12, NULL, '2024-03-04 16:53:52.063676+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ed3450e3-9f05-4f86-a11b-8e80efa1cb78', 'Зарезервировано', 13, NULL, '2024-03-04 16:53:56.129691+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b5ddfb4a-cfe7-4bbf-baf0-d60eacd25d08', 'Зарезервировано', 14, NULL, '2024-03-04 16:54:00.665081+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0c2870ff-2ee7-41e3-b94c-fcc9f8188989', 'Зарезервировано', 15, NULL, '2024-03-04 16:54:05.1619+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0d6dd0d0-51db-46e3-9608-7e9325e2f3b2', 'Зарезервировано', 16, NULL, '2024-03-04 16:54:09.062592+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('92ab9e0f-de9c-4d14-bac8-2c1f0536ed0f', 'Зарезервировано', 17, NULL, '2024-03-04 16:54:12.409954+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('96ae92b0-6c98-49c6-b83e-fed8a966bb2b', 'Зарезервировано', 18, NULL, '2024-03-04 16:54:16.906312+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('602ba776-50da-4497-8c17-79657da8ceac', 'Зарезервировано', 19, NULL, '2024-03-04 16:54:20.529937+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0c032fc8-af70-4ea6-88a3-5361ea17b079', 'Экраноплан', 20, NULL, '2024-03-04 16:58:15.644058+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('64557088-6cc0-48fc-baaa-6324df413002', 'Экраноплан', 21, NULL, '2024-03-04 16:58:20.727802+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('4ce84732-1c2f-4f6e-adf8-64780a68cc05', 'Экраноплан', 22, NULL, '2024-03-04 16:58:24.863919+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('53c51ea4-6224-4c5c-a103-35fa04481e3a', 'Экраноплан', 23, NULL, '2024-03-04 16:58:26.736024+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2a2d4110-a50e-4067-a5f4-2399717e9536', 'Экраноплан', 24, NULL, '2024-03-04 16:58:28.960026+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9b6c2ba9-4516-4e0a-bff0-9ba1e7de49d5', 'Экраноплан', 25, NULL, '2024-03-04 16:58:30.336597+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('666eddb7-525d-494b-b042-7daa7b4f7e70', 'Экраноплан', 26, NULL, '2024-03-04 16:58:31.647923+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('02a615f9-c630-4bfb-99ab-441591d14683', 'Экраноплан', 27, NULL, '2024-03-04 16:58:34.84791+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0ddb874c-604a-4b96-8d6b-443d453f06a5', 'Экраноплан', 28, NULL, '2024-03-04 16:58:37.032355+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e260a22d-57da-4210-b6ff-a166b8113d07', 'Экраноплан', 29, NULL, '2024-03-04 16:58:39.168184+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2ba52907-64f6-4bc7-908d-984c6c624472', 'Высокоскоростное судно', 40, NULL, '2024-03-04 16:59:40.072261+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9839a184-8ae8-4496-ae7c-0c9127b009a4', 'Высокоскоростное судно', 41, NULL, '2024-03-04 16:59:45.464392+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('a5516121-7c3e-4164-9332-c521fe29da8c', 'Высокоскоростное судно', 43, NULL, '2024-03-04 16:59:55.27198+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('5e2606e5-bdc1-422c-93c2-c4629c94046e', 'Высокоскоростное судно', 44, NULL, '2024-03-04 16:59:59.799973+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8b55820d-0505-400f-82e3-e8bc116284c7', 'Высокоскоростное судно', 45, NULL, '2024-03-04 17:00:03.023996+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d6df58ed-0fa1-470d-90af-47c47c91e0a5', 'Высокоскоростное судно', 46, NULL, '2024-03-04 17:00:05.896385+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8325fe10-42e1-484e-86ab-546913ecdab8', 'Высокоскоростное судно', 47, NULL, '2024-03-04 17:00:08.240012+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('54c8a233-955a-4377-980b-331189abe742', 'Высокоскоростное судно', 48, NULL, '2024-03-04 17:00:11.400123+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('4ee3d661-2a31-45e1-b1b2-a4a3272f3327', 'Высокоскоростное судно', 49, NULL, '2024-03-04 17:00:14.567856+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('47e16788-103e-4d24-99ce-2e35b901b5ae', 'Высокоскоростное судно', 42, NULL, '2024-03-04 17:00:34.497959+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('cf802f2e-51fe-4f5e-8845-ebf9f2062a57', 'Пассажирское судно', 60, NULL, '2024-03-04 17:01:34.081566+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('07a7d270-b97d-4b38-92b8-00470685f7f8', 'Пассажирское судно', 61, NULL, '2024-03-04 17:01:38.322236+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f927e6cc-c14a-4368-878b-cda6f252336b', 'Пассажирское судно', 62, NULL, '2024-03-04 17:01:41.824045+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('44b6b68f-ae0e-4077-b266-b9081d516a4a', 'Пассажирское судно', 63, NULL, '2024-03-04 17:01:44.279909+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('96b153f8-4ab4-4d45-b0df-f3b7660ad9b6', 'Пассажирское судно', 64, NULL, '2024-03-04 17:01:47.000118+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d0317d2f-cc29-4e3c-bc56-8d5d622f0215', 'Пассажирское судно', 65, NULL, '2024-03-04 17:01:48.871653+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('946cc807-b32a-4581-a0fa-3fd8ac283217', 'Пассажирское судно', 66, NULL, '2024-03-04 17:01:50.368288+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f275a39c-9393-42c5-8f85-95e28d9c5c00', 'Пассажирское судно', 67, NULL, '2024-03-04 17:01:52.663936+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('40d4d415-eba4-424a-90eb-6d1d32807912', 'Пассажирское судно', 68, NULL, '2024-03-04 17:01:55.863641+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b8877cd6-2c9e-442c-804a-99e4edaa2cf9', 'Пассажирское судно', 69, NULL, '2024-03-04 17:01:57.759729+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1c8d8d60-40a7-4752-bddd-e3798849eddf', 'Грузовое судно', 70, NULL, '2024-03-04 17:03:40.969378+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f78dbf46-4786-4c55-a742-42dc321647d0', 'Грузовое судно', 71, NULL, '2024-03-04 17:03:44.751958+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8d746d92-d29c-45c2-9e0c-6d57d828d7bd', 'Грузовое судно', 72, NULL, '2024-03-04 17:03:46.616073+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('74c9c123-ed15-45a3-afb6-7040811001ed', 'Грузовое судно', 73, NULL, '2024-03-04 17:03:48.512382+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b2529a58-1a8c-4790-9db3-400f44e078d0', 'Грузовое судно', 74, NULL, '2024-03-04 17:03:50.151941+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2d8aff1c-45b6-4fa2-9f19-280415076a0d', 'Грузовое судно', 75, NULL, '2024-03-04 17:03:52.295842+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8dc05578-9a85-4743-91d9-4e4877027824', 'Грузовое судно', 76, NULL, '2024-03-04 17:03:54.064634+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d06f294e-955f-4c60-ad70-8fbd16c257c9', 'Грузовое судно', 77, NULL, '2024-03-04 17:03:55.976102+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ca87a933-40e4-47e8-b482-9fef985b080d', 'Грузовое судно', 78, NULL, '2024-03-04 17:03:58.479511+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('78fa9ca9-f1fc-4cc7-8506-908bceb9bdc1', 'Грузовое судно', 79, NULL, '2024-03-04 17:04:00.712129+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('bd133cf1-a41e-4a7e-a768-27021c0a3632', 'Танкер', 80, NULL, '2024-03-04 17:05:21.112452+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('bd305cc6-705d-48b7-b26b-9a4b442a274a', 'Танкер', 81, NULL, '2024-03-04 17:05:23.871912+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('61e6de43-d1bf-4326-9a24-07922beee7a1', 'Танкер', 82, NULL, '2024-03-04 17:05:26.159524+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e52b8b41-83cf-49b9-b312-a80020d181cd', 'Танкер', 83, NULL, '2024-03-04 17:05:28.040427+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2ccefbbe-7a66-49b9-9e51-716aaabc9ced', 'Танкер', 84, NULL, '2024-03-04 17:05:29.960458+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f67e70b0-12bb-4198-a14a-eca52d7f7bd2', 'Танкер', 85, NULL, '2024-03-04 17:05:31.360085+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('778e5ea0-4d19-4872-82de-27420f8e213d', 'Танкер', 86, NULL, '2024-03-04 17:05:32.464373+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ea73112e-2cfb-4350-9cee-062712c483e7', 'Танкер', 87, NULL, '2024-03-04 17:05:33.935896+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ab261156-dc1a-4351-b218-bb55c15aae7a', 'Танкер', 88, NULL, '2024-03-04 17:05:35.951718+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('daaeb0b5-4cb2-44e8-ac85-9c333750b356', 'Танкер', 89, NULL, '2024-03-04 17:05:38.255987+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('7ad7433b-997a-41d6-ba1a-7f0d8c946dcf', 'Другой тип', 90, NULL, '2024-03-04 17:06:21.56001+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f3ab727f-9382-4018-94d4-869ab289e64d', 'Другой тип', 91, NULL, '2024-03-04 17:06:25.800116+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('840e02d2-278f-4ab7-9ac3-81f351738269', 'Другой тип', 92, NULL, '2024-03-04 17:06:30.959893+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('6665b6c0-89fe-44bb-a6aa-02cdfb0f3349', 'Другой тип', 93, NULL, '2024-03-04 17:06:34.025294+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8fbf49f3-ccbf-4db3-9ad5-f4c1ff3d08a9', 'Другой тип', 94, NULL, '2024-03-04 17:06:36.031792+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e416a1f0-90cc-4ab9-b1e2-25c082d1801c', 'Другой тип', 95, NULL, '2024-03-04 17:06:37.791609+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('780a0cf9-9026-4bdc-9c81-78ec1f06d5ee', 'Другой тип', 96, NULL, '2024-03-04 17:06:39.519956+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9e380f83-f7ed-46c9-8b8e-f205f669b189', 'Другой тип', 97, NULL, '2024-03-04 17:06:41.060588+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('85cf17de-6a40-4991-9ec2-03d4ee395593', 'Другой тип', 98, NULL, '2024-03-04 17:06:42.952691+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('82197bb6-3261-4c2c-aca8-030f76224059', 'Другой тип', 99, NULL, '2024-03-04 17:06:44.67993+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('af4e7522-d8cf-4c2e-852c-2b180d241a28', 'Рыболовецкое судно', 30, NULL, '2024-03-04 17:08:39.209589+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('a67cd8c5-9d5f-4af8-8bf9-c3b39b9fe5c0', 'Буксирующее судно', 31, NULL, '2024-03-04 17:09:29.209201+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b5e69bfd-bfc6-4390-8d81-5168f6693551', 'Буксирующее, Д>200м или Ш>25м', 32, NULL, '2024-03-04 17:10:27.801498+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('52499bea-d26f-4088-bd8c-2d1a89b655b9', 'Земснаряд', 33, NULL, '2024-03-04 17:11:19.225525+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('c75037f4-58a9-46c7-aed8-4112c4810268', 'Водолазное судно', 34, NULL, '2024-03-04 17:12:16.865175+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('7ea1bfa8-b11a-4b1e-b207-5d91590f913c', 'Военное судно', 35, NULL, '2024-03-04 17:12:39.177442+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1c5d747d-6e6b-48da-9156-d9cb11a01aed', 'Парусное судно', 36, NULL, '2024-03-04 17:13:29.58514+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d2b20f7e-a33d-4276-848d-0e7445593aa5', 'Яхта', 37, NULL, '2024-03-04 17:14:17.441355+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e51eda6b-f523-4b37-bdd0-0d7442e3d406', 'Лоцманское судно', 50, NULL, '2024-03-04 17:14:55.249972+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ee07e35f-9751-4627-b0d8-bedadb06c457', 'Поисково-спасательное судно', 51, NULL, '2024-03-04 17:15:22.817359+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('98a1cead-47d3-41e1-b0d8-b728da823937', 'Буксир', 52, NULL, '2024-03-04 17:15:47.705255+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f3e31ad9-b765-4b13-adee-21249aa76034', 'Портовое вспомогательное судно', 53, NULL, '2024-03-04 17:16:22.801596+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('886d9dea-8928-4a91-a570-4dc3a3165240', 'Очистное судно', 54, NULL, '2024-03-04 17:16:54.841476+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1ff7893b-df6c-41db-a837-3fd7c9ce2166', 'Судно службы надзора', 55, NULL, '2024-03-04 17:17:19.066242+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d8f691a0-e6c1-4031-8d04-46297495e28e', 'Медицинский транспорт', 58, NULL, '2024-03-04 17:17:52.657711+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1ae91d55-3e67-4945-9d8d-00d956f75659', 'Судно вне вооруженного конфликта', 59, NULL, '2024-03-04 17:18:33.066414+03', NULL);
	END IF;
END$$;
  
  -- Table: public.actors

-- DROP TABLE IF EXISTS public.actors;

CREATE TABLE IF NOT EXISTS public.actors
(
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 101 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 ),
    string_id character varying COLLATE pg_catalog."default" NOT NULL,
    begin_time timestamp without time zone NOT NULL DEFAULT timezone('UTC'::text, CURRENT_TIMESTAMP),
    description character varying COLLATE pg_catalog."default",
    CONSTRAINT actors_pkey PRIMARY KEY (id),
    CONSTRAINT one_login_one_record UNIQUE (string_id)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.actors
    OWNER to uvtsadmin;

COMMENT ON TABLE public.actors
    IS 'Список пользователей проводящих операции с... Если операции журналируемы - требуется сссылаться на запись этой таблицы ';

COMMENT ON COLUMN public.actors.id
    IS 'Идентификатор записи. ';

COMMENT ON COLUMN public.actors.string_id
    IS 'Строка идентифицирующая запись. Так же уникальна в рамках таблицы. Сейчас это login.  ';

COMMENT ON COLUMN public.actors.begin_time
    IS 'Время добавления';

COMMENT ON COLUMN public.actors.description
    IS 'Описание записи';

COMMENT ON CONSTRAINT one_login_one_record ON public.actors
    IS 'Строка идентифицирующая запись должна быть в таблице один раз (пока даты удаления нет) ';

-- Table: public.targetclasses

CREATE TABLE IF NOT EXISTS public.targetclasses
(
    class_id_as_text_uuid character varying COLLATE pg_catalog."default",
    name character varying NOT NULL COLLATE pg_catalog."default",
    symbol_color character varying COLLATE pg_catalog."default",
    label_color character varying COLLATE pg_catalog."default",
    is_deleted boolean NOT NULL DEFAULT true,
    CONSTRAINT "Class_id_as_text_uuid_pkey" PRIMARY KEY (class_id_as_text_uuid)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

COMMENT ON COLUMN public.targetclasses.class_id_as_text_uuid
    IS 'Идентификатор класса как UUID в виде текста. ';

COMMENT ON COLUMN public.targetclasses.name
    IS 'Наименование класса виде текста. ';

COMMENT ON COLUMN public.targetclasses.symbol_color
    IS 'Цвет символа цели класса виде текста из десятичных числовых представлений цветов одной или более палитр через запятую. ';

COMMENT ON COLUMN public.targetclasses.label_color
    IS 'Цвет символа цели класса виде текста из десятичных числовых представлений цветов одной или более палитр через запятую. ';

COMMENT ON COLUMN public.targetclasses.is_deleted
    IS 'Признак того что класс удален и не используется. ';

  -- Table: public.archive_registry

-- DROP TABLE IF EXISTS public.archive_registry;

CREATE TABLE IF NOT EXISTS public.archive_registry
(
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 ),
    table_name character varying COLLATE pg_catalog."default" NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone NOT NULL,
    data_begin_time timestamp without time zone,
    data_end_time timestamp without time zone,
    description character varying COLLATE pg_catalog."default",
    actor_id character varying COLLATE pg_catalog."default",
    CONSTRAINT archive_registry_pkey PRIMARY KEY (id),
    CONSTRAINT one_record_per_archive_table UNIQUE (table_name)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.archive_registry
    OWNER to admin;

COMMENT ON TABLE public.archive_registry
    IS 'Реестр архивов';

COMMENT ON COLUMN public.archive_registry.id
    IS 'Идентификатор архива';

COMMENT ON COLUMN public.archive_registry.table_name
    IS 'Имя таблицы с данными';

COMMENT ON COLUMN public.archive_registry.begin_time
    IS 'Время начала архива';

COMMENT ON COLUMN public.archive_registry.end_time
    IS 'Время конца архива';

COMMENT ON COLUMN public.archive_registry.data_begin_time
    IS 'Время начала данных в архиве';

COMMENT ON COLUMN public.archive_registry.data_end_time
    IS 'Время конца данных в архиве';

COMMENT ON COLUMN public.archive_registry.description
    IS 'Описание';

COMMENT ON COLUMN public.archive_registry.actor_id
    IS 'Идентификатор создателя архива';

COMMENT ON CONSTRAINT one_record_per_archive_table ON public.archive_registry
    IS 'Только одна запись про одну таблица архивных данных';

--------------

  -- Table: public.archive_topics

-- DROP TABLE IF EXISTS public.archive_topics;

CREATE TABLE IF NOT EXISTS public.archive_topics
(
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 ),
    topic_name character varying COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT archive_topics_pkey PRIMARY KEY (id),
    CONSTRAINT one_record_per_arch_topics_table UNIQUE (topic_name)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.archive_topics
    OWNER to admin;

COMMENT ON TABLE public.archive_topics
    IS 'Реестр имен топиков для всех архивов';

COMMENT ON COLUMN public.archive_registry.id
    IS 'Идентификатор топика';

COMMENT ON CONSTRAINT one_record_per_arch_topics_table ON public.archive_topics
    IS 'Только одна запись про имя топика';


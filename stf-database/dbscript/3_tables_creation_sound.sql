-- \c stf_database uvtsadmin;
-- Table: public.onair_audio

-- DROP TABLE IF EXISTS public.onair_audio;

CREATE TABLE IF NOT EXISTS public.onair_audio
(
    id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    data_source character varying COLLATE pg_catalog."default" NOT NULL,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    CONSTRAINT onair_audio_pkey PRIMARY KEY (id)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

COMMENT ON TABLE public.onair_audio
    IS 'Таблица переговоров в эфире. ';

COMMENT ON COLUMN public.onair_audio.id
    IS 'Идентификатор.';

COMMENT ON COLUMN public.onair_audio.data_source
    IS 'Идентификатор источника.';

COMMENT ON COLUMN public.onair_audio.begin_time
    IS 'Время начала записи.';

COMMENT ON COLUMN public.onair_audio.end_time
    IS 'Время окончания записи.';

CREATE TABLE IF NOT EXISTS public.radioserver_export_data
(
    record_id bigint NOT NULL GENERATED ALWAYS AS IDENTITY ( INCREMENT 1 START 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 ),
    id integer NOT NULL,
    channel character varying COLLATE pg_catalog."default" NOT NULL,
    in_transmit boolean NOT NULL DEFAULT false,
    begin_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    CONSTRAINT radioserver_export_data_pkey PRIMARY KEY (record_id),
    CONSTRAINT radioserver_export_data_begin_before_end CHECK (end_time IS NULL OR begin_time < end_time)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.radioserver_export_data
    OWNER to uvtsadmin;

COMMENT ON TABLE public.radioserver_export_data
    IS 'Таблица регистрации изменений радиоканала и его режима для источников аудио';

COMMENT ON COLUMN public.radioserver_export_data.id
    IS 'Идентификатор (номер) станции в конфигурации Radio Server';

COMMENT ON COLUMN public.radioserver_export_data.channel
    IS 'Канал, обозначение его. И это может быть не просто номер. его никак не обрабатываем - только отображаем - поэтому текст.';

COMMENT ON COLUMN public.radioserver_export_data.in_transmit
    IS 'Признак передачи. По умолчанию false - прием.';

COMMENT ON COLUMN public.radioserver_export_data.begin_time
    IS 'Время начала жизни этой записи...';

COMMENT ON COLUMN public.radioserver_export_data.end_time
    IS 'Время окончания жизни этой записи';

COMMENT ON CONSTRAINT radioserver_export_data_begin_before_end ON public.radioserver_export_data
    IS 'Окончание позже начала.';

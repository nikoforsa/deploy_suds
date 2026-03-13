-- \c stf_database uvtsadmin;

-- Table: public.hwalarms

CREATE TABLE IF NOT EXISTS public.hwalarms
(
    id uuid NOT NULL,
    starttime timestamp without time zone NOT NULL,
    endtime timestamp without time zone,
    text character varying COLLATE pg_catalog."default" NOT NULL,
    description character varying COLLATE pg_catalog."default",
    alarmsourcecomponentid character varying COLLATE pg_catalog."default",
	recordpos bigint NOT NULL,

    CONSTRAINT hwalarms_pkey PRIMARY KEY (id),
    CONSTRAINT create_bedore_delete CHECK (starttime < endtime)
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.hwalarms
    OWNER to uvtsadmin;

COMMENT ON TABLE public.hwalarms
    IS 'Таблица для хранения состояний тревог оборудования. Для получения среза состояний тревог в момент времени ';

COMMENT ON COLUMN public.hwalarms.id
    IS 'Идентификатор записи в этой таблице - UUID';

COMMENT ON COLUMN public.hwalarms.recordpos
    IS 'Смещение начала тревоги в топике тревог оборудования';

COMMENT ON COLUMN public.hwalarms.text
    IS 'Текстовая запись события';

COMMENT ON COLUMN public.hwalarms.starttime
    IS 'Время возникновения тревоги';

COMMENT ON COLUMN public.hwalarms.endtime
    IS 'Время окончания тревоги';

COMMENT ON CONSTRAINT create_bedore_delete ON public.hwalarms
    IS 'Создано должно быть раньше чем завершено';


-- Table: public.viewed_hwalarms

-- DROP TABLE IF EXISTS public.viewed_hwalarms;

CREATE TABLE IF NOT EXISTS public.viewed_hwalarms
(
    alarm_id uuid NOT NULL,
    arm_id character varying COLLATE pg_catalog."default" NOT NULL,
    operator character varying COLLATE pg_catalog."default" NOT NULL DEFAULT 'John Dow'::character varying,
    CONSTRAINT "one_hwalarm-one_arm-once" PRIMARY KEY (alarm_id, arm_id),
    CONSTRAINT "TheHwalarm" FOREIGN KEY (alarm_id)
        REFERENCES public.hwalarms (id) MATCH FULL
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)
WITH (
    OIDS = FALSE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.viewed_hwalarms
    OWNER to uvtsadmin;

COMMENT ON TABLE public.viewed_hwalarms
    IS 'Подтрерждения тревог: кто, на каком АРМе какую тревогу "посмотрел"';

COMMENT ON COLUMN public.viewed_hwalarms.alarm_id
    IS 'Тревога из hwalarms, id eё.';

COMMENT ON COLUMN public.viewed_hwalarms.arm_id
    IS 'Строка, идентификатор арма  - ID. его можно найти в ini файле в секции CONFIG.';

COMMENT ON COLUMN public.viewed_navigation_alarms.operator
    IS 'Имя оператора. Нет таблицы операторов - просто имя, но поле обязательное. John Dow - по умолчанию.';

-- PROCEDURE: public.on_system_status_srv_restart(timestamp without time zone)

-- DROP PROCEDURE IF EXISTS public.on_system_status_srv_restart(timestamp without time zone);

CREATE OR REPLACE PROCEDURE public.on_system_status_srv_restart(end_time timestamp without time zone)
LANGUAGE 'sql'
AS $BODY$
UPDATE hwalarms
SET endtime = end_time
WHERE endtime is null
$BODY$;

ALTER PROCEDURE public.on_system_status_srv_restart(timestamp without time zone)
    OWNER to uvtsadmin;

COMMENT ON PROCEDURE public.on_system_status_srv_restart(timestamp without time zone)
    IS 'Процедура, которая вызывается при старте сервера статуса системы';


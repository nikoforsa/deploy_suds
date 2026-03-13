-- \c stf_database uvtsadmin;
/*DATA*/

INSERT INTO public.custom_charts(id, name) VALUES (1, 'Карта пользователя');

INSERT INTO public.custom_charts(id, name) VALUES (2, 'Системная карта');

INSERT INTO public.custom_charts(id, name) VALUES (3, 'Маршрутные линии');

INSERT INTO public.custom_chart_layers(id, chart_id, begin_time) SELECT id, id, '2024-06-30 21:00:00.000000' FROM custom_charts;

INSERT INTO public.custom_chart_layer_changes (id, name, begin_time) SELECT id, name, '2023-06-30 21:00:00.000000' FROM custom_charts;

ALTER TABLE IF EXISTS public.custom_chart_layers
    ALTER COLUMN id SET GENERATED ALWAYS;

INSERT INTO public.identification_sources(id, type, source_name, begin_time)
  VALUES (0, 0, 'АИС', '2023-12-31 21:00:00');

INSERT INTO public.identification_sources(id, type, source_name, begin_time)
  VALUES (1, 1, 'База данных', '2023-12-31 21:00:00');

INSERT INTO public.identification_sources(id, type, source_name, begin_time)
  VALUES (2, 2, 'Ручной ввод', '2023-12-31 21:00:00');
  
/* Deny to insret new predefined identification_sources with id < 3, id - AutoIncrement */
ALTER TABLE IF EXISTS public.identification_sources
    ALTER COLUMN id SET GENERATED ALWAYS;

	--Заполнени таблицы vesseltype
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('bdfe780d-cf81-4da0-850f-b3a05ccc16fe', 'Зарезервировано', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('7b707de5-77dc-4375-8e10-93a0be5fc5f1', 'Экраноплан', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', 'Высокоскоростное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('f5fe1929-4693-48ac-90ed-effd41b02510', 'Пассажирское судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('b2ec5b96-7f06-4c38-90fc-a41293661706', 'Грузовое судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('1de0a003-3079-4066-8036-f44df92a1272', 'Танкер', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('59e31050-886b-4cc3-b3ce-39f2a5241009', 'Другой тип', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('b78373f3-e8bb-460e-a85a-6fbb86813689', 'Рыболовецкое судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('a9aa6d58-5f8d-4dd3-840a-e399b69fa5c9', 'Буксирующее судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('c732b679-558f-4e15-871d-033f1392752d', 'Буксирующее, Д>200м или Ш>25м', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('c404bbad-6b78-4a56-90a4-a3945fc8377e', 'Земснаряд', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('26caf7ce-1190-4338-aaca-cc65643d2195', 'Водолазное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('81643e63-b0ad-4ab1-b589-ce7b452cc844', 'Военное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('5e736226-1b3b-496c-b120-73b43db5ab37', 'Парусное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('55e86a8a-a1c7-4ef6-a483-3db42a4ad90e', 'Яхта', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('6d478f89-7bfa-4e22-bf60-3d841401686b', 'Лоцманское судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('464ef717-8b80-4588-a305-58deef7fed28', 'Поисково-спасательное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('da060aa2-de0a-4080-8dda-38ea646a92b6', 'Буксир', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('fe986f2b-f1d7-41df-9502-181b8b0a63ef', 'Портовое вспомогательное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('d86f6a95-39f4-4480-96b1-57ba105bff91', 'Очистное судно', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('f08883c3-3625-4486-bfc5-ee038318e4ca', 'Судно службы надзора', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('1b565551-9d00-4800-928a-b8755ea9b4da', 'Медицинский транспорт', '2024-03-04 16:16:42.52439+03', NULL);
INSERT INTO public.vesseltype (id, name, datereg, datedel) VALUES ('2e3eac26-0fdd-4e33-a3ab-fc4ba7135c34', 'Судно вне вооруженного конфликта', '2024-03-04 16:16:42.52439+03', NULL);

--Заполнение таблицы vesseltypeais
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('6931a70f-0e5e-4b28-9e62-881af3c7d792', 'Зарезервировано', 10, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:53:40.869093+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('c85751c1-0fba-490f-86d9-ff3d265bf6d4', 'Зарезервировано', 11, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:53:48.097089+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ba80011a-139a-4b70-90f8-0de16d903cb8', 'Зарезервировано', 12, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:53:52.063676+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ed3450e3-9f05-4f86-a11b-8e80efa1cb78', 'Зарезервировано', 13, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:53:56.129691+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b5ddfb4a-cfe7-4bbf-baf0-d60eacd25d08', 'Зарезервировано', 14, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:00.665081+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0c2870ff-2ee7-41e3-b94c-fcc9f8188989', 'Зарезервировано', 15, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:05.1619+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0d6dd0d0-51db-46e3-9608-7e9325e2f3b2', 'Зарезервировано', 16, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:09.062592+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('92ab9e0f-de9c-4d14-bac8-2c1f0536ed0f', 'Зарезервировано', 17, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:12.409954+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('96ae92b0-6c98-49c6-b83e-fed8a966bb2b', 'Зарезервировано', 18, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:16.906312+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('602ba776-50da-4497-8c17-79657da8ceac', 'Зарезервировано', 19, 'bdfe780d-cf81-4da0-850f-b3a05ccc16fe', '2024-03-04 16:54:20.529937+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0c032fc8-af70-4ea6-88a3-5361ea17b079', 'Экраноплан', 20, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:15.644058+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('64557088-6cc0-48fc-baaa-6324df413002', 'Экраноплан', 21, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:20.727802+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('4ce84732-1c2f-4f6e-adf8-64780a68cc05', 'Экраноплан', 22, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:24.863919+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('53c51ea4-6224-4c5c-a103-35fa04481e3a', 'Экраноплан', 23, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:26.736024+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2a2d4110-a50e-4067-a5f4-2399717e9536', 'Экраноплан', 24, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:28.960026+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9b6c2ba9-4516-4e0a-bff0-9ba1e7de49d5', 'Экраноплан', 25, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:30.336597+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('666eddb7-525d-494b-b042-7daa7b4f7e70', 'Экраноплан', 26, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:31.647923+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('02a615f9-c630-4bfb-99ab-441591d14683', 'Экраноплан', 27, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:34.84791+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('0ddb874c-604a-4b96-8d6b-443d453f06a5', 'Экраноплан', 28, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:37.032355+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e260a22d-57da-4210-b6ff-a166b8113d07', 'Экраноплан', 29, '7b707de5-77dc-4375-8e10-93a0be5fc5f1', '2024-03-04 16:58:39.168184+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2ba52907-64f6-4bc7-908d-984c6c624472', 'Высокоскоростное судно', 40, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 16:59:40.072261+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9839a184-8ae8-4496-ae7c-0c9127b009a4', 'Высокоскоростное судно', 41, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 16:59:45.464392+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('a5516121-7c3e-4164-9332-c521fe29da8c', 'Высокоскоростное судно', 43, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 16:59:55.27198+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('5e2606e5-bdc1-422c-93c2-c4629c94046e', 'Высокоскоростное судно', 44, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 16:59:59.799973+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8b55820d-0505-400f-82e3-e8bc116284c7', 'Высокоскоростное судно', 45, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:03.023996+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d6df58ed-0fa1-470d-90af-47c47c91e0a5', 'Высокоскоростное судно', 46, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:05.896385+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8325fe10-42e1-484e-86ab-546913ecdab8', 'Высокоскоростное судно', 47, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:08.240012+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('54c8a233-955a-4377-980b-331189abe742', 'Высокоскоростное судно', 48, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:11.400123+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('4ee3d661-2a31-45e1-b1b2-a4a3272f3327', 'Высокоскоростное судно', 49, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:14.567856+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('47e16788-103e-4d24-99ce-2e35b901b5ae', 'Высокоскоростное судно', 42, 'e45a4fc9-3d3c-45cf-b1e5-25f85101b5e3', '2024-03-04 17:00:34.497959+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('cf802f2e-51fe-4f5e-8845-ebf9f2062a57', 'Пассажирское судно', 60, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:34.081566+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('07a7d270-b97d-4b38-92b8-00470685f7f8', 'Пассажирское судно', 61, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:38.322236+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f927e6cc-c14a-4368-878b-cda6f252336b', 'Пассажирское судно', 62, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:41.824045+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('44b6b68f-ae0e-4077-b266-b9081d516a4a', 'Пассажирское судно', 63, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:44.279909+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('96b153f8-4ab4-4d45-b0df-f3b7660ad9b6', 'Пассажирское судно', 64, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:47.000118+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d0317d2f-cc29-4e3c-bc56-8d5d622f0215', 'Пассажирское судно', 65, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:48.871653+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('946cc807-b32a-4581-a0fa-3fd8ac283217', 'Пассажирское судно', 66, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:50.368288+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f275a39c-9393-42c5-8f85-95e28d9c5c00', 'Пассажирское судно', 67, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:52.663936+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('40d4d415-eba4-424a-90eb-6d1d32807912', 'Пассажирское судно', 68, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:55.863641+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b8877cd6-2c9e-442c-804a-99e4edaa2cf9', 'Пассажирское судно', 69, 'f5fe1929-4693-48ac-90ed-effd41b02510', '2024-03-04 17:01:57.759729+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1c8d8d60-40a7-4752-bddd-e3798849eddf', 'Грузовое судно', 70, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:40.969378+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f78dbf46-4786-4c55-a742-42dc321647d0', 'Грузовое судно', 71, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:44.751958+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8d746d92-d29c-45c2-9e0c-6d57d828d7bd', 'Грузовое судно', 72, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:46.616073+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('74c9c123-ed15-45a3-afb6-7040811001ed', 'Грузовое судно', 73, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:48.512382+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b2529a58-1a8c-4790-9db3-400f44e078d0', 'Грузовое судно', 74, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:50.151941+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2d8aff1c-45b6-4fa2-9f19-280415076a0d', 'Грузовое судно', 75, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:52.295842+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8dc05578-9a85-4743-91d9-4e4877027824', 'Грузовое судно', 76, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:54.064634+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d06f294e-955f-4c60-ad70-8fbd16c257c9', 'Грузовое судно', 77, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:55.976102+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ca87a933-40e4-47e8-b482-9fef985b080d', 'Грузовое судно', 78, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:03:58.479511+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('78fa9ca9-f1fc-4cc7-8506-908bceb9bdc1', 'Грузовое судно', 79, 'b2ec5b96-7f06-4c38-90fc-a41293661706', '2024-03-04 17:04:00.712129+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('bd133cf1-a41e-4a7e-a768-27021c0a3632', 'Танкер', 80, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:21.112452+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('bd305cc6-705d-48b7-b26b-9a4b442a274a', 'Танкер', 81, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:23.871912+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('61e6de43-d1bf-4326-9a24-07922beee7a1', 'Танкер', 82, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:26.159524+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e52b8b41-83cf-49b9-b312-a80020d181cd', 'Танкер', 83, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:28.040427+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('2ccefbbe-7a66-49b9-9e51-716aaabc9ced', 'Танкер', 84, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:29.960458+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f67e70b0-12bb-4198-a14a-eca52d7f7bd2', 'Танкер', 85, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:31.360085+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('778e5ea0-4d19-4872-82de-27420f8e213d', 'Танкер', 86, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:32.464373+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ea73112e-2cfb-4350-9cee-062712c483e7', 'Танкер', 87, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:33.935896+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ab261156-dc1a-4351-b218-bb55c15aae7a', 'Танкер', 88, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:35.951718+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('daaeb0b5-4cb2-44e8-ac85-9c333750b356', 'Танкер', 89, '1de0a003-3079-4066-8036-f44df92a1272', '2024-03-04 17:05:38.255987+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('7ad7433b-997a-41d6-ba1a-7f0d8c946dcf', 'Другой тип', 90, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:21.56001+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f3ab727f-9382-4018-94d4-869ab289e64d', 'Другой тип', 91, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:25.800116+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('840e02d2-278f-4ab7-9ac3-81f351738269', 'Другой тип', 92, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:30.959893+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('6665b6c0-89fe-44bb-a6aa-02cdfb0f3349', 'Другой тип', 93, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:34.025294+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('8fbf49f3-ccbf-4db3-9ad5-f4c1ff3d08a9', 'Другой тип', 94, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:36.031792+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e416a1f0-90cc-4ab9-b1e2-25c082d1801c', 'Другой тип', 95, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:37.791609+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('780a0cf9-9026-4bdc-9c81-78ec1f06d5ee', 'Другой тип', 96, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:39.519956+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('9e380f83-f7ed-46c9-8b8e-f205f669b189', 'Другой тип', 97, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:41.060588+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('85cf17de-6a40-4991-9ec2-03d4ee395593', 'Другой тип', 98, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:42.952691+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('82197bb6-3261-4c2c-aca8-030f76224059', 'Другой тип', 99, '59e31050-886b-4cc3-b3ce-39f2a5241009', '2024-03-04 17:06:44.67993+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('af4e7522-d8cf-4c2e-852c-2b180d241a28', 'Рыболовецкое судно', 30, 'b78373f3-e8bb-460e-a85a-6fbb86813689', '2024-03-04 17:08:39.209589+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('a67cd8c5-9d5f-4af8-8bf9-c3b39b9fe5c0', 'Буксирующее судно', 31, 'a9aa6d58-5f8d-4dd3-840a-e399b69fa5c9', '2024-03-04 17:09:29.209201+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('b5e69bfd-bfc6-4390-8d81-5168f6693551', 'Буксирующее, Д>200м или Ш>25м', 32, 'c732b679-558f-4e15-871d-033f1392752d', '2024-03-04 17:10:27.801498+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('52499bea-d26f-4088-bd8c-2d1a89b655b9', 'Земснаряд', 33, 'c404bbad-6b78-4a56-90a4-a3945fc8377e', '2024-03-04 17:11:19.225525+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('c75037f4-58a9-46c7-aed8-4112c4810268', 'Водолазное судно', 34, '26caf7ce-1190-4338-aaca-cc65643d2195', '2024-03-04 17:12:16.865175+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('7ea1bfa8-b11a-4b1e-b207-5d91590f913c', 'Военное судно', 35, '81643e63-b0ad-4ab1-b589-ce7b452cc844', '2024-03-04 17:12:39.177442+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1c5d747d-6e6b-48da-9156-d9cb11a01aed', 'Парусное судно', 36, '5e736226-1b3b-496c-b120-73b43db5ab37', '2024-03-04 17:13:29.58514+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d2b20f7e-a33d-4276-848d-0e7445593aa5', 'Яхта', 37, '55e86a8a-a1c7-4ef6-a483-3db42a4ad90e', '2024-03-04 17:14:17.441355+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('e51eda6b-f523-4b37-bdd0-0d7442e3d406', 'Лоцманское судно', 50, '6d478f89-7bfa-4e22-bf60-3d841401686b', '2024-03-04 17:14:55.249972+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('ee07e35f-9751-4627-b0d8-bedadb06c457', 'Поисково-спасательное судно', 51, '464ef717-8b80-4588-a305-58deef7fed28', '2024-03-04 17:15:22.817359+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('98a1cead-47d3-41e1-b0d8-b728da823937', 'Буксир', 52, 'da060aa2-de0a-4080-8dda-38ea646a92b6', '2024-03-04 17:15:47.705255+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('f3e31ad9-b765-4b13-adee-21249aa76034', 'Портовое вспомогательное судно', 53, 'fe986f2b-f1d7-41df-9502-181b8b0a63ef', '2024-03-04 17:16:22.801596+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('886d9dea-8928-4a91-a570-4dc3a3165240', 'Очистное судно', 54, 'd86f6a95-39f4-4480-96b1-57ba105bff91', '2024-03-04 17:16:54.841476+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1ff7893b-df6c-41db-a837-3fd7c9ce2166', 'Судно службы надзора', 55, 'f08883c3-3625-4486-bfc5-ee038318e4ca', '2024-03-04 17:17:19.066242+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('d8f691a0-e6c1-4031-8d04-46297495e28e', 'Медицинский транспорт', 58, '1b565551-9d00-4800-928a-b8755ea9b4da', '2024-03-04 17:17:52.657711+03', NULL);
INSERT INTO public.vesseltypeais (id, name, number, idvesseltype, datereg, datedel) VALUES ('1ae91d55-3e67-4945-9d8d-00d956f75659', 'Судно вне вооруженного конфликта', 59, '2e3eac26-0fdd-4e33-a3ab-fc4ba7135c34', '2024-03-04 17:18:33.066414+03', NULL);


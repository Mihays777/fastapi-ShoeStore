-- База данных приложения заказа обуви «Чудо Обувь» (MS SQL Server)
-- Повторный запуск пересоздаёт таблицы и возвращает исходные данные
IF DB_ID(N'ChudoObuv') IS NULL
    CREATE DATABASE ChudoObuv;
GO
USE ChudoObuv;
GO
DROP TABLE IF EXISTS dbo.order_item, dbo.customer_order, dbo.stock_item, dbo.shoe_size,
    dbo.product, dbo.manufacturer, dbo.subcategory, dbo.category, dbo.app_user, dbo.role;
GO
CREATE TABLE dbo.role (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE dbo.app_user (
    id INT IDENTITY PRIMARY KEY,
    last_name NVARCHAR(100) NOT NULL,
    first_name NVARCHAR(100) NOT NULL,
    middle_name NVARCHAR(100) NOT NULL,
    login NVARCHAR(50) NOT NULL UNIQUE,
    role_id INT NOT NULL REFERENCES dbo.role(id)
);
CREATE TABLE dbo.category (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dbo.subcategory (
    id INT IDENTITY PRIMARY KEY,
    category_id INT NOT NULL REFERENCES dbo.category(id),
    name NVARCHAR(100) NOT NULL,
    UNIQUE (category_id, name)
);
CREATE TABLE dbo.manufacturer (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dbo.product (
    id INT IDENTITY PRIMARY KEY,
    subcategory_id INT NOT NULL REFERENCES dbo.subcategory(id),
    manufacturer_id INT NOT NULL REFERENCES dbo.manufacturer(id),
    name NVARCHAR(200) NOT NULL,
    description NVARCHAR(1000) NOT NULL,
    composition NVARCHAR(1000) NOT NULL,
    image NVARCHAR(100) NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    UNIQUE (name, manufacturer_id)
);
CREATE TABLE dbo.shoe_size (
    id INT IDENTITY PRIMARY KEY,
    value DECIMAL(4, 1) NOT NULL UNIQUE
);
CREATE TABLE dbo.stock_item (
    id INT IDENTITY PRIMARY KEY,
    product_id INT NOT NULL REFERENCES dbo.product(id),
    size_id INT NOT NULL REFERENCES dbo.shoe_size(id),
    quantity INT NOT NULL CHECK (quantity >= 0),
    UNIQUE (product_id, size_id)
);
CREATE TABLE dbo.customer_order (
    id INT IDENTITY PRIMARY KEY,
    order_date DATE NOT NULL,
    user_id INT NOT NULL REFERENCES dbo.app_user(id)
);
CREATE TABLE dbo.order_item (
    id INT IDENTITY PRIMARY KEY,
    order_id INT NOT NULL REFERENCES dbo.customer_order(id) ON DELETE CASCADE,
    stock_item_id INT NOT NULL REFERENCES dbo.stock_item(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE (order_id, stock_item_id)
);
GO
-- Учётная запись, под которой подключается приложение
IF SUSER_ID(N'test') IS NULL
    CREATE LOGIN test WITH PASSWORD = '12345', CHECK_POLICY = OFF;
GO
IF USER_ID(N'test') IS NULL
    CREATE USER test FOR LOGIN test;
ALTER ROLE db_datareader ADD MEMBER test;
ALTER ROLE db_datawriter ADD MEMBER test;
GO

SET IDENTITY_INSERT dbo.role ON;
INSERT INTO dbo.role (id, name) VALUES (1, N'Администратор');
INSERT INTO dbo.role (id, name) VALUES (2, N'Менеджер');
INSERT INTO dbo.role (id, name) VALUES (3, N'Авторизованный пользователь');
SET IDENTITY_INSERT dbo.role OFF;
GO
SET IDENTITY_INSERT dbo.app_user ON;
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (1, N'Иванов', N'Иван', N'Сергеевич', N'isivanov', 1);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (2, N'Петров', N'Пётр', N'Алексеевич', N'papetrov', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (3, N'Сидорова', N'Анна', N'Дмитриевна', N'asidorova', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (4, N'Кузнецова', N'Екатерина', N'Андреевна', N'ekuznetsova', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (5, N'Смирнов', N'Дмитрий', N'Владимирович', N'dsmirnov', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (6, N'Попов', N'Алексей', N'Николаевич', N'apopov', 1);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (7, N'Васильева', N'Ольга', N'Игоревна', N'ovasileva', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (8, N'Соколов', N'Павел', N'Викторович', N'psokolov', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (9, N'Михайлова', N'Татьяна', N'Юрьевна', N'tmikhailova', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (10, N'Новикова', N'Наталья', N'Сергеевна', N'nnovikova', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (11, N'Фёдоров', N'Андрей', N'Максимович', N'afedorov', 1);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (12, N'Морозов', N'Сергей', N'Павлович', N'smorozov', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (13, N'Волкова', N'Юлия', N'Александровна', N'jvolkova', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (14, N'Алексеев', N'Артём', N'Евгеньевич', N'aalekseev', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (15, N'Лебедева', N'Ирина', N'Владимировна', N'ilebedeva', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (16, N'Егоров', N'Никита', N'Денисович', N'negorov', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (17, N'Павлова', N'Елена', N'Петровна', N'epavlova', 3);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (18, N'Козлов', N'Роман', N'Олегович', N'rkozlov', 1);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (19, N'Степанова', N'Виктория', N'Романовна', N'vstepanova', 2);
INSERT INTO dbo.app_user (id, last_name, first_name, middle_name, login, role_id) VALUES (20, N'Николаев', N'Владимир', N'Иванович', N'vnikolaev', 3);
SET IDENTITY_INSERT dbo.app_user OFF;
GO
SET IDENTITY_INSERT dbo.category ON;
INSERT INTO dbo.category (id, name) VALUES (1, N'Детская обувь');
INSERT INTO dbo.category (id, name) VALUES (2, N'Женская обувь');
INSERT INTO dbo.category (id, name) VALUES (3, N'Мужская обувь');
SET IDENTITY_INSERT dbo.category OFF;
GO
SET IDENTITY_INSERT dbo.subcategory ON;
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (1, 1, N'Кроссовки');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (2, 1, N'Сапоги');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (3, 1, N'Босоножки');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (4, 1, N'Туфли');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (5, 2, N'Сапоги');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (6, 2, N'Босоножки');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (7, 2, N'Туфли');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (8, 2, N'Кроссовки');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (9, 3, N'Кроссовки');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (10, 3, N'Туфли');
INSERT INTO dbo.subcategory (id, category_id, name) VALUES (11, 3, N'Ботинки');
SET IDENTITY_INSERT dbo.subcategory OFF;
GO
SET IDENTITY_INSERT dbo.manufacturer ON;
INSERT INTO dbo.manufacturer (id, name) VALUES (1, N'Малыш-Спорт');
INSERT INTO dbo.manufacturer (id, name) VALUES (2, N'Топ-Топ');
INSERT INTO dbo.manufacturer (id, name) VALUES (3, N'Лапушка');
INSERT INTO dbo.manufacturer (id, name) VALUES (4, N'Тёплые ножки');
INSERT INTO dbo.manufacturer (id, name) VALUES (5, N'Северята');
INSERT INTO dbo.manufacturer (id, name) VALUES (6, N'Весна');
INSERT INTO dbo.manufacturer (id, name) VALUES (7, N'Здоровый шаг');
INSERT INTO dbo.manufacturer (id, name) VALUES (8, N'Карапуз');
INSERT INTO dbo.manufacturer (id, name) VALUES (9, N'Маленький франт');
INSERT INTO dbo.manufacturer (id, name) VALUES (10, N'Барбари');
INSERT INTO dbo.manufacturer (id, name) VALUES (11, N'Твой комфорт');
INSERT INTO dbo.manufacturer (id, name) VALUES (12, N'Стиль и комфорт');
INSERT INTO dbo.manufacturer (id, name) VALUES (13, N'Кожевенные традиции');
INSERT INTO dbo.manufacturer (id, name) VALUES (14, N'Модный силуэт');
INSERT INTO dbo.manufacturer (id, name) VALUES (15, N'Азимут');
INSERT INTO dbo.manufacturer (id, name) VALUES (16, N'Берестов');
SET IDENTITY_INSERT dbo.manufacturer OFF;
GO
SET IDENTITY_INSERT dbo.product ON;
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (1, 1, 1, N'Кроссовки детские «Звёздочка» экокожа', N'Кроссовки детские «Звёздочка» экокожа. Производитель: ООО «Малыш-Спорт», г. Смоленск', N'Верх — экокожа (полиуретан на хлопковой основе), подкладка — хлопок 100%, подошва — ПВХ', N'IMG_KS_195217.png', 2190.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (2, 1, 2, N'Кроссовки детские «Гонщик» экокожа', N'Кроссовки детские «Гонщик» экокожа. Производитель: Фабрика «Топ-Топ», г. Киров', N'Верх — экокожа (микрофибра), подкладка — текстиль сетчатый (полиэстер), подошва — термопластичная резина (ТЭП)', N'IMG_KS_195213.png', 2490.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (3, 1, 3, N'Кроссовки детские «Радуга» экокожа перфорированная', N'Кроссовки детские «Радуга» экокожа перфорированная. Производитель: ИП Смирнова Л.В. (бренд «Лапушка»), г. Вологда', N'Верх — экокожа перфорированная, вставки — нейлон, стелька — ортопедическая с латексной подушкой, подошва — ЭВА', N'IMG_KS_195222.png', 1990.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (4, 2, 4, N'Сапожки детские «Снежинка» зимние на меху', N'Сапожки детские «Снежинка» зимние на меху. Производитель: ООО «Тёплые ножки», г. Новосибирск', N'Верх — экокожа морозостойкая, утеплитель — искусственный мех (акрил 70%, полиэстер 30%), подкладка — флис, подошва — термоэластопласт (ТЭП)', N'IMG_KB_185501.png', 3490.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (5, 2, 5, N'Сапожки детские «Медвежонок» демисезонные непромокаемые', N'Сапожки детские «Медвежонок» демисезонные непромокаемые. Производитель: Компания «Северята», г. Архангельск', N'Верх — плащёвая ткань с водоотталкивающей пропиткой (полиэстер 100%), отделка — экокожа, подкладка — микрофибра, мембрана — AirTex, подошва — резина', N'IMG_KB_164816.png', 3190.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (6, 2, 6, N'Сапожки детские «Принцесса» кожаные', N'Сапожки детские «Принцесса» кожаные. Производитель: Мастерская «Весна», г. Тула', N'Верх — натуральная кожа (КРС), подкладка — шерсть натуральная (70%), байка (30%), стелька — войлочная, подошва — полиуретан', N'IMG_KB_164811.png', 4290.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (7, 3, 7, N'Сандалии детские «Пчёлка» ортопедические летние', N'Сандалии детские «Пчёлка» ортопедические летние. Производитель: ООО «Здоровый шаг», г. Воронеж', N'Верх — нубук натуральный, подкладка — кожа растительного дубления, стелька — анатомическая с супинатором (латекс + пробка), подошва — каучук', N'IMG_KSd_195207.png', 2790.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (8, 3, 8, N'Сандалии детские «Морячок» текстильные с фиксатором', N'Сандалии детские «Морячок» текстильные с фиксатором. Производитель: ИП Кузнецов А.Д. (бренд «Карапуз»), г. Краснодар', N'Верх — джинсовая ткань (хлопок 100%), окантовка — искусственная кожа, подкладка — хлопок, подошва — ЭВА лёгкая', N'IMG_KSd_185508.png', 1690.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (9, 4, 9, N'Туфли детские «Бантик» лаковые праздничные', N'Туфли детские «Бантик» лаковые праздничные. Производитель: Дом обуви «Маленький франт», г. Москва', N'Верх — искусственная лаковая кожа (ПВХ), носок усиленный — термопластичный полиуретан, подкладка — кожа искусственная дышащая, стелька — анатомическая с амортизацией, подошва — полиуретан', N'IMG_KSho_185512.png', 2390.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (10, 5, 10, N'Сапоги зимние натуральная кожа', N'Сапоги женские зимние, нескользящая, устойчивая подошва, натуральный мех. Производитель: Дом обуви «Барбари», г. Новороссийск', N'Верх — натуральная кожа, подкладка — евромех, натуральный мех, текстильный утеплитель, подошва — резина', N'IMG_WB_170905.png', 25000.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (11, 5, 10, N'Сапоги осенние натуральная кожа', N'Сапоги женские демисезонные из высококачественной натуральной кожи. Производитель: Дом обуви «Барбари», г. Новороссийск', N'Верх — натуральная кожа, подкладка — текстильный утеплитель, стелька — текстиль, подошва — ТПР', N'IMG_WB_170859.png', 15000.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (12, 5, 11, N'Сапоги трубы демисезонные замшевые', N'Сапоги женские демисезонные замшевые. Производитель: ОАО «Твой комфорт», г. Ярославль', N'Верх — натуральная замша, утепленные, тракторная подошва, стелька — байка, подошва — резина', N'IMG_WB_170906.png', 17000.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (13, 6, 12, N'Босоножки «Песчаный берег» коричневые', N'Коричневая кожаная модель с открытым носком, боковой пряжкой и закрытым каблуком. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург', N'Верх — 100% козья кожа, подкладка — 100% кожа; подошва: 100% кожа', N'IMG_WSd_174332.png', 7500.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (14, 6, 13, N'Женские босоножки «Черный кофе» со скульптурным каблуком', N'Открытый носок и ремешок со сборной пряжкой, низкий каблук и резиновая подошва гарантируют комфорт. Производитель: ЗАО «Кожевенные традиции», г. Вятка', N'Верх — кожа собственного производств, подкладка — кожа; подошва: резина', N'IMG_WSd_185156.png', 5600.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (15, 6, 14, N'Босоножки женские «Летний бриз»', N'Босоножки женские кожаные белые, регулируемый ремешок, закрытый каблук и кожаная подошва. Производитель: ООО «Модный силуэт», г. Кострома', N'Верх — натуральная кожа, подкладка — натуральная кожа, подошва — кожа', N'IMG_WSd_185551.png', 7130.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (16, 7, 14, N'Демисезонные туфли натуральная кожа', N'Комфортные лаконичные лодочки, классический дизайна с современными акцентами. Производитель: ООО «Модный силуэт», г. Кострома', N'Верх — натуральная овечья кожа, подкладка и стелька — натуральная овечья кожа, подошва — резина', N'IMG_WSho_174409.png', 12340.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (17, 7, 13, N'Туфли женские натуральная кожа с металлическими вставками', N'Стильные туфли для весеннего и летнего сезона. Производитель: ЗАО «Кожевенные традиции», г. Вятка', N'Верх — натуральная телячьей кожа, металлическая пряжка, подкладка и стелька— натуральная овечья кожа, подошва — резина', N'IMG_WSho_185202.png', 7757.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (18, 7, 12, N'Туфли классические лодочки натуральная кожа', N'Модель из натуральной кожи, классический острый носок и изящная шпилька. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург', N'Верх — натуральная кожа, подкладка и стелька — натуральная кожа, подошва — тунит', N'IMG_WSho_185545.png', 7550.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (19, 8, 2, N'Кроссовки белые с оранжевым и красным', N'Многослойный верх из кожи и текстиля. Производитель: Фабрика «Топ-Топ», г. Киров', N'Верх — 70% кожа, 30% текстиль, подкладка — текстиль, подошва — резина', N'IMG_WS_174110.png', 9450.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (20, 8, 2, N'Кроссовки летние кожаные', N'Уверенность на каждом шагу. Материал обеспечивает долговечность и комфорт при носке. Производитель: Фабрика «Топ-Топ», г. Киров', N'Верх — 87% кожа, 11% текстиль, 2% синтетика; подкладка: 100% текстиль; подошва: резина, пластик', N'IMG_WS_185528.png', 8565.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (21, 8, 12, N'Кроссовки кожаные', N'Кроссовки женские из натуральной кожи. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург', N'Верх — натуральная кожа, подкладка — кожа, подошва — полиуретан', N'IMG_WS_185535.png', 8765.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (22, 8, 12, N'Кроссовки «Стиль и комфорт»', N'Кроссовки женские из натуральной кожи и синтетических материалов, сетчатые вставки. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург', N'Верх — 70% кожа, 20% полиамид, 10% полиуретан; подкладка — текстиль, подошва — ТПУ', N'IMG_WS_185538.png', 7795.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (23, 9, 15, N'Кроссовки для бега «Драйв»', N'Сочетание стиля, комфорта и современных технологий. Производитель: Фабрика «Азимут», г. Санкт-Петербург', N'Верх — сетка, подкладка — текстиль, подошва — резина', N'IMG_MS_185531.png', 6550.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (24, 9, 15, N'Кроссовки «Азимут Бег»', N'Универсальный выбор для повседневного использования. Производитель: Фабрика «Азимут», г. Санкт-Петербург', N'Верх — 6% кожа, 29% текстиль, 15% полимерные материалы; подкладка — 100% текстиль; подошва — полимерные материалы, резина', N'IMG_MS_185532.png', 7890.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (25, 9, 2, N'Кроссовки', N'Кроссовки для мужчин, идеальное сочетание стиля и комфорта. Производитель: Фабрика «Топ-Топ», г. Киров', N'Верх — 56% кожа, 29% текстиль, 15% полимерные материалы; подкладка — 100% текстиль; подошва — полимерные материалы, резина', N'IMG_MS_185533.png', 9567.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (26, 10, 10, N'Черные туфли в классическом стиле', N'Модель выполнена из натуральной кожи, на резиновой подошве. Производитель: Дом обуви «Барбари», г. Новороссийск', N'Верх — натуральная кожа, подкладка — текстиль, стелька — натуральная кожа, подошва — резина', N'IMG_MSho_190514.png', 24569.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (27, 10, 16, N'Туфли мужские светлые классика демисезонные', N'Туфли на низком каблуке кожаные', N'Верх — натуральная кожа, подкладка — текстиль, стелька — натуральная кожа, подошва — ТЭП', N'IMG_MSho_190518.png', 10155.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (28, 10, 16, N'Туфли из натуральной кожи', N'Модель выполнена из натуральной кожи, на резиновой подошве, поддеживает классический и деловой стиль образов. Производитель: Дом обуви «Берестов», г. Москва', N'Верх — натуральная кожа, подкладка — натуральная кожа, стелька — натуральная кожа, подошва — резина', N'IMG_MSho_191612.png', 25625.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (29, 11, 10, N'Ботинки мужские демисезонные', N'Ботинки из натуральной кожи темно-коричневого и черного цвета на шнурках. Производитель: Дом обуви «Берестов», г. Москва', N'Верх — натуральная кожа, подкладка — текстиль, подошва — искусственный материал', N'IMG_MB_174349.png', 21500.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (30, 11, 13, N'Ботинки черные из натуральной кожи', N'Ботинки представляют баланс традиций и современности. Выполнены из натуральной кожи насыщенного черного цвета. Производитель: ЗАО «Кожевенные традиции», г. Вятка', N'Верх — натуральная кожа, подкладка — ворсин, стелька — ворсин, подошва — тунит', N'IMG_MB_191200.png', 14567.0);
INSERT INTO dbo.product (id, subcategory_id, manufacturer_id, name, description, composition, image, price) VALUES (31, 11, 10, N'Ботинки зимние классические', N'Выбор на каждый день — натуральная кожа, натуральный мех. Производитель: Дом обуви «Барбари», г. Новороссийск', N'Верх — натуральная кожа, подкладка — натуральный мех, стелька — натуральный мех, подошва — ТЭП', N'IMG_MB_191205.png', 15670.0);
SET IDENTITY_INSERT dbo.product OFF;
GO
SET IDENTITY_INSERT dbo.shoe_size ON;
INSERT INTO dbo.shoe_size (id, value) VALUES (1, 18.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (2, 19.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (3, 20.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (4, 21.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (5, 22.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (6, 23.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (7, 24.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (8, 25.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (9, 26.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (10, 27.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (11, 28.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (12, 29.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (13, 30.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (14, 31.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (15, 32.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (16, 33.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (17, 34.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (18, 35.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (19, 36.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (20, 36.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (21, 37.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (22, 37.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (23, 38.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (24, 38.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (25, 39.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (26, 39.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (27, 40.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (28, 40.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (29, 41.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (30, 41.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (31, 42.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (32, 42.5);
INSERT INTO dbo.shoe_size (id, value) VALUES (33, 43.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (34, 44.0);
INSERT INTO dbo.shoe_size (id, value) VALUES (35, 45.0);
SET IDENTITY_INSERT dbo.shoe_size OFF;
GO
SET IDENTITY_INSERT dbo.stock_item ON;
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (1, 1, 3, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (2, 1, 4, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (3, 1, 5, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (4, 1, 6, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (5, 1, 7, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (6, 1, 8, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (7, 2, 16, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (8, 2, 17, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (9, 3, 2, 30);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (10, 3, 3, 30);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (11, 4, 2, 15);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (12, 4, 3, 15);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (13, 5, 4, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (14, 5, 5, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (15, 5, 6, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (16, 6, 1, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (17, 6, 2, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (18, 6, 3, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (19, 7, 4, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (20, 7, 5, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (21, 7, 6, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (22, 7, 7, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (23, 8, 10, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (24, 8, 11, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (25, 8, 12, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (26, 8, 13, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (27, 9, 1, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (28, 9, 2, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (29, 9, 3, 7);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (30, 10, 19, 12);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (31, 10, 21, 12);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (32, 11, 25, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (33, 11, 27, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (34, 12, 21, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (35, 12, 25, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (36, 12, 27, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (37, 13, 19, 10);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (38, 13, 21, 10);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (39, 13, 23, 10);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (40, 13, 25, 10);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (41, 13, 27, 10);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (42, 14, 18, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (43, 15, 21, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (44, 15, 25, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (45, 15, 27, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (46, 16, 19, 25);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (47, 16, 21, 25);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (48, 16, 23, 25);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (49, 17, 19, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (50, 17, 23, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (51, 17, 25, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (52, 17, 27, 4);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (53, 18, 18, 9);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (54, 18, 23, 9);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (55, 19, 18, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (56, 19, 19, 2);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (57, 20, 21, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (58, 20, 22, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (59, 20, 23, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (60, 20, 24, 5);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (61, 21, 18, 16);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (62, 21, 19, 16);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (63, 21, 23, 16);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (64, 21, 25, 16);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (65, 22, 18, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (66, 22, 23, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (67, 23, 30, 18);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (68, 23, 31, 18);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (69, 23, 32, 18);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (70, 23, 33, 18);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (71, 24, 23, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (72, 24, 24, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (73, 24, 25, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (74, 24, 26, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (75, 24, 27, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (76, 24, 29, 50);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (77, 25, 29, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (78, 25, 31, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (79, 25, 34, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (80, 26, 27, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (81, 26, 29, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (82, 26, 33, 23);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (83, 27, 31, 15);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (84, 27, 33, 15);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (85, 27, 34, 15);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (86, 28, 34, 3);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (87, 29, 29, 1);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (88, 29, 31, 1);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (89, 30, 31, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (90, 30, 33, 20);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (91, 31, 29, 30);
INSERT INTO dbo.stock_item (id, product_id, size_id, quantity) VALUES (92, 31, 31, 30);
SET IDENTITY_INSERT dbo.stock_item OFF;
GO
SET IDENTITY_INSERT dbo.customer_order ON;
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (1, N'20260402', 3);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (2, N'20260405', 17);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (3, N'20260408', 7);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (4, N'20260412', 15);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (5, N'20260418', 12);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (6, N'20260422', 9);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (7, N'20260425', 14);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (8, N'20260428', 20);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (9, N'20260505', 5);
INSERT INTO dbo.customer_order (id, order_date, user_id) VALUES (10, N'20260508', 17);
SET IDENTITY_INSERT dbo.customer_order OFF;
GO
SET IDENTITY_INSERT dbo.order_item ON;
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (1, 1, 1, 1, 2190.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (2, 1, 20, 1, 2790.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (3, 2, 30, 1, 25000.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (4, 2, 39, 1, 7500.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (5, 3, 34, 1, 17000.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (6, 3, 57, 1, 8565.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (7, 3, 65, 1, 7795.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (8, 4, 50, 1, 7757.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (9, 4, 48, 1, 12340.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (10, 4, 44, 1, 7130.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (11, 4, 62, 1, 8765.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (12, 4, 32, 1, 15000.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (13, 5, 77, 1, 9567.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (14, 5, 87, 1, 21500.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (15, 5, 73, 1, 7890.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (16, 6, 80, 1, 24569.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (17, 6, 89, 1, 14567.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (18, 6, 91, 1, 15670.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (19, 7, 16, 1, 4290.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (20, 7, 2, 2, 2190.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (21, 7, 24, 1, 1690.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (22, 8, 86, 1, 25625.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (23, 8, 75, 3, 7890.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (24, 8, 70, 2, 6550.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (25, 9, 7, 1, 2490.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (26, 9, 14, 2, 3190.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (27, 10, 53, 1, 7550.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (28, 10, 43, 1, 7130.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (29, 10, 46, 1, 12340.0);
INSERT INTO dbo.order_item (id, order_id, stock_item_id, quantity, unit_price) VALUES (30, 10, 61, 2, 8765.0);
SET IDENTITY_INSERT dbo.order_item OFF;
GO

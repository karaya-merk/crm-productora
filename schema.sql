-- ============================================
-- CRM Productora de Eventos — Schema Supabase
-- Ejecutar en: Supabase → SQL Editor → New query
-- ============================================

-- Tabla de perfiles y roles de usuario
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text,
  nombre text,
  rol text check (rol in ('admin','ejecutiva','asistente')) default 'ejecutiva',
  encargado_nombre text,
  meta_mensual numeric default 40000,
  created_at timestamp with time zone default now()
);

-- Tabla principal de leads
create table if not exists public.leads (
  id bigserial primary key,
  numero int,
  nombre text,
  empresa text not null,
  encargado text,
  posicion text,
  telefono text,
  telefono_fijo text,
  correo text,
  comentarios text,
  estado text default 'Nuevo',
  monto numeric default 0,
  dias_sin_contacto int default 0,
  fecha_ultimo_contacto date,
  fecha_proximo_contacto date,
  reunion text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Tabla de actividades / historial
create table if not exists public.actividades (
  id bigserial primary key,
  lead_id bigint references public.leads(id) on delete cascade,
  usuario_email text,
  usuario_nombre text,
  tipo text,
  descripcion text,
  created_at timestamp with time zone default now()
);

-- Tabla de configuración departamental
create table if not exists public.config (
  id int primary key default 1,
  meta_departamento numeric default 200000,
  updated_at timestamp with time zone default now()
);

insert into public.config (id, meta_departamento) values (1, 200000)
on conflict (id) do nothing;

-- RLS (Row Level Security)
alter table public.profiles enable row level security;
alter table public.leads enable row level security;
alter table public.actividades enable row level security;
alter table public.config enable row level security;

-- Políticas: admin ve todo, ejecutiva ve sus leads, asistente ve todo
create policy "Profiles: usuario ve el suyo" on public.profiles
  for select using (auth.uid() = id);

create policy "Profiles: admin ve todos" on public.profiles
  for all using (
    exists (select 1 from public.profiles where id = auth.uid() and rol = 'admin')
  );

create policy "Leads: admin y asistente ven todos" on public.leads
  for all using (
    exists (select 1 from public.profiles where id = auth.uid() and rol in ('admin','asistente'))
  );

create policy "Leads: ejecutiva ve los suyos" on public.leads
  for select using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and rol = 'ejecutiva'
      and encargado_nombre = leads.encargado
    )
  );

create policy "Leads: ejecutiva edita los suyos" on public.leads
  for update using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and rol = 'ejecutiva'
      and encargado_nombre = leads.encargado
    )
  );

create policy "Actividades: todos pueden insertar" on public.actividades
  for insert with check (auth.uid() is not null);

create policy "Actividades: todos pueden leer" on public.actividades
  for select using (auth.uid() is not null);

create policy "Config: todos leen" on public.config
  for select using (auth.uid() is not null);

create policy "Config: solo admin edita" on public.config
  for update using (
    exists (select 1 from public.profiles where id = auth.uid() and rol = 'admin')
  );

-- Función para crear perfil automáticamente al registrarse
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, nombre, rol)
  values (new.id, new.email, new.raw_user_meta_data->>'nombre', coalesce(new.raw_user_meta_data->>'rol','ejecutiva'));
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ============================================
-- DATOS INICIALES — 106 leads de la base
-- ============================================
insert into public.leads (numero,nombre,empresa,encargado,posicion,telefono,correo,comentarios,estado,dias_sin_contacto) values
(1,'Margarita Mora','DISAL','Sofia','Gerente de Marca','8468-9213','marmora@disal.cr','','Nuevo',0),
(2,'Fabiola Solorzano','DISAL','Sofia','Gerente de Marca','6071-1881','fsolorzano@disal.cr','','Nuevo',0),
(3,'Geani Vargas','DISAL','Sofia','Gerente de Marca','8332-4604','gevargas@disal.cr','','Nuevo',0),
(4,'Mar Santamaría','DISAL','Sofia','Gerente de Marca','6420-4356','msantamaria@disal.cr','','Nuevo',0),
(5,'Diego Retana','BIMBO','Sofia','Trade Marketing','7077-4632','diego.retana@grupobimbo.com','','Nuevo',0),
(6,'Leah Filloy','PRUMISA','Hannia','Gerente de Marca','8828-0883','lfilloy@prumisa.com','Se contacta, pero esta en reunion, se le envia correo','Contactado',2),
(7,'Diana Guzmán','COAMESA','Sofia','Gerente de Marca','8821-7286','dguzman@coamesa.com','','Nuevo',0),
(8,'—','DISTRIBUIDORA LUCEMA','Sofia','','2582-9000','','','Nuevo',0),
(9,'Walter Vega / Karen Gonzalez','CIAMESA','Hannia','Gerente de mercadeo','2436-7000','wvega@ciamesa.com','Se envia correo a don Walter y a Karen','Contactado',3),
(10,'—','MERCORICA','Sofia','','2296-5966','recepcioncr@mercorica.com','','Nuevo',0),
(11,'Viviana Mora','MERCORICA','Hannia','Encargada de mercadeo','2296-5966','vmora@mercorica.com','','Nuevo',0),
(12,'—','DISTRIBUIDORA MERCASA','Sofia','','2217-3600','comunicaciones.mercasa@grupointeca.com','','Nuevo',0),
(13,'—','DISTRIBUIDORA JF TEXTIL','Hannia','','','infodjf@distribuidorajf.com','No tengo claro quien es según google','Nuevo',0),
(14,'Elvin','Spoon','Sofia','Gerente de Marca','7086-6954','','','Nuevo',0),
(15,'Oscar Cascante','ROMA','Hannia','Gerente de Marca','7005-1019','ocascante@pastasroma.com','Ya se procedió con el contacto via WS','Contactado',2),
(16,'—','DOS PINOS','Sofia','','2508-2525','centrodecontactos@dospinos.com','','Nuevo',0),
(17,'—','POZUELO','Hannia','','2299-1234','servicioalcliente@pozuelo.com','','Nuevo',0),
(18,'Bryan Picado','COCACOLA FENSA','Sofia','Encargado de compras','800-7436-773','bryan.picado@kof.com','','Nuevo',0),
(19,'—','FIFCO','Hannia','','','','Envié correo no contestaron llamadas','Contactado',5),
(20,'—','POPS','Sofia','','','servicioalcliente@pops.co.cr','','Nuevo',0),
(21,'Daniel Fariñas','POPS','Hannia','','','dfarinas@pops.co.cr','','Nuevo',0),
(22,'Suhaila Hurtado','JACKS','Sofia','','','shurtado@jacks.co.cr','','Nuevo',0),
(23,'Virginia Araya','COSECHA DORADA','Hannia','','','varaya@cosecha-dorada.com','Se contacta y solicita reunión, indica que nos contactarían','Contactado',4),
(24,'Alexandra Sanabria','Nutri Snacks','Sofia','','','asanabria@nutrisnacks.com','','Nuevo',0),
(25,'—','NIKKOS','Hannia','','8427-4545','consumidor@nikkos.cr','Envié WS no contestaron llamadas','Contactado',7),
(26,'Adrian Barahona','Luxor (Grupo Diveco)','Hannia','','7052-1686','adrian.barahona.cr@luxorcolchones.com','Se logra agendar para miércoles 01 abril','Propuesta',1),
(27,'Magaly Tabash','NIKKOS','Sofia','','84274545','mtabash@nikkos.cr','','Nuevo',0),
(28,'María Teresa Zamora','Grupo Raven','Hannia','','7131-7809','mzamora@gruporaven.com','Se envia correo via whatsapp','Contactado',3),
(29,'Juan Carlos Duran','NESTLÉ','Leonardo','','','Juan.Duran@cr.nestle.com','','Nuevo',0),
(30,'Karla Espinoza','NESTLÉ','Leonardo','','','Karla.Espinoza@cr.nestle.com','','Nuevo',0),
(31,'Karla Medrano','NESTLÉ','Leonardo','','','Karla.Medrano@cr.nestle.com','','Nuevo',0),
(32,'Karla Chavarria','NESTLÉ','Leonardo','','','Karla.Chavarria@cr.nestle.com','','Nuevo',0),
(33,'Cindy Castro','NESTLÉ','Leonardo','','','Cindy.Castro@cr.nestle.com','','Nuevo',0),
(34,'Jose Benavides','NESTLÉ','Leonardo','','','Jose.Benavides@cr.nestle.com','','Nuevo',0),
(35,'Maria Fernanda Sanchez','NESTLÉ','Leonardo','','','maria.sanchez@cr.nestle.com','','Nuevo',0),
(36,'Yeiry Moreno','NESTLÉ','Leonardo','','8706-9484','Yeiry.Moreno@cr.nestle.com','','Nuevo',0),
(37,'Mariam Gomez','Grupo Ancla','Sofia','','6296-1178','mariam.gomez@grupoancla.co.cr','','Nuevo',0),
(38,'Ericka Obando','La Casa del Tanque','Hannia','','7114-4572','mercadeo@lacasadeltanque.com','','Nuevo',0),
(39,'Fiorella Leon','Promerica','Sofia','','','fleon@promerica.fi.cr','','Nuevo',0),
(40,'Alejandro Delgado','Promerica','Sofia','','','jdelgadoq@promerica.fi.cr','','Nuevo',0),
(41,'Nancy Badilla','Promerica','Sofia','','','nbadilla@promerica.fi.cr','','Nuevo',0),
(42,'Adriana Vega','McCormick','Kenneth','','7287-8689','adriana_vega@mccormick.com','','Nuevo',0),
(43,'Carolina Abarca','McCormick','Kenneth','','8725-8199','carolina_abarcarivas@mccormick.com','','Nuevo',0),
(44,'Carlos Muñoz','McCormick','Kenneth','','','carlos_alberto_munoz@mccormick.com','','Nuevo',0),
(45,'Ana Maria Villalta','Spoon','Sofia','','7086-7245','avillalta@fascr.com','','Nuevo',0),
(46,'Karina Montoya','Coamesa','Sofia','','8825-4821','kmontoya@coamesa.com','','Nuevo',0),
(47,'Ana Cristina Blessing','Loreal','Kenneth','','','anacristina.blessing@loreal.com','','Nuevo',0),
(48,'Susana Fuentes','Loreal','Kenneth','','','Susana.FUENTES@loreal.com','','Nuevo',0),
(49,'Fausto Obando','Mar Profundo','Kenneth','','7020-6582','fobando@marprofundocr.com','','Nuevo',0),
(50,'Melany Granados','Spectrum','Hannia','','7296-8548','melany.granados@la.spectrumbrands.com','','Nuevo',0),
(51,'Johanna López','Spectrum','Hannia','','','Johanna.Lopez@la.spectrumbrands.com','','Nuevo',0),
(52,'Cristina Chaverri','Componentes el Orbe','Sofia','','','cchaverri@orbe.co.cr','','Nuevo',0),
(53,'Mauren','Mafisa','Sofia','','6069-3864','mercadeo@mafisacr.com','','Nuevo',0),
(54,'Adriana Espinoza','CMQ Col. Microbiólogos','Hannia','','8334-8642','','Contactar para ofrecer servicios y obtener reunión','Pendiente',0),
(55,'Angie Díaz','Clínica Católica','Sofia','','','mercadeo@hilc.cr','','Pendiente',0),
(56,'Vanessa Sánchez','Metrocom','Sofia','','2106-1995','Vanessa.sanchez@metrocom.cr','','Nuevo',0),
(57,'Bryan Morera','Redbull','Hannia','','64208893','Bryan.morera@redbull.com','Contactar al correo para enviar información','Nuevo',0),
(58,'Mauricio Vargas','Mugui','Hannia','','7071-9069','publicidad@muguisa.com','Contactar y brindar servicio','Nuevo',0),
(59,'Mario Andrés Monge','KEIMA','Sofia','','2297-5474','Ventas@keimacr.com','','Nuevo',0),
(60,'Karol Palavicini','Grupo Dipo / Ferrero Roche','Hannia','','2522-6000','karol.palavicini@grupo-dipo.com','Contactar para brindar servicios','Nuevo',0),
(61,'Miguel Cespedes','Programador','Hannia','','83140993','micastro60@yahoo.com','','Perdido',14),
(62,'Juan Cespedes','Japdeva','Hannia','','60267031','juancescha@hotmail.com','','Perdido',14),
(63,'Grace Ramírez','CCSS','Hannia','','83839203','graceramirez01@hotmail.com','','Perdido',10),
(64,'Daniel Vilches','Papeles Okdala','Hannia','','72468170','Danielvilches@papelesokdla.com','','Contactado',4),
(65,'Jose Solano','Agua Montaña','Sofia Bonilla','','86796282','jsolano@h2O.co.cr','','Nuevo',0),
(66,'Santiago Artavia','Old Fashioned Mixology','Sofia Bonilla','','88669444','thiago_load@hotmail.com','','Nuevo',0),
(67,'Joselin Retana','Hogar','Sofia Bonilla','','70210614','jossretana20@gmail.com','','Perdido',10),
(68,'Celeste Herrera','Tacticas','Sofia Bonilla','','63712847','marcelocastillosolis5@gmail.com','','Nuevo',0),
(69,'Hellen Morales','—','Sofia Bonilla','','71530136','helenmoralesmora@gmail.com','','Nuevo',0),
(70,'Denisse Bermúdez','Ceviches y Caldosas Afrande','Sofia Bonilla','','60782907','ortizdenisse834@gmail.com','','Nuevo',0),
(71,'Abigail Pérez','Panal','Sofia','','','aperez@dispanal.co.cr','','Nuevo',0),
(72,'Moisés Abarca','Coamesa Big','Sofia','','89821730','mabarca@coamesa.com','','Nuevo',0),
(73,'José Pablo Fernández','Soplado','Hannia','','','jpfernandez@sopladocr.com','','Nuevo',0),
(74,'Jerónimo Aguilar','Seven Pharma','Hannia','','','jaguilar@sevenpharma.net','','Nuevo',0),
(75,'Mauricio Araya','Laboratorios Barly','Sofia','','','maraya@newportcorp.net','','Nuevo',0),
(76,'Yohanny Anzola','Oriflame','Hannia','','','yohanny.anzola@oriflame.co.cr','','Nuevo',0),
(77,'Oficinas Centrales','AutoDeli','Sofia','','','','','Nuevo',0),
(78,'Carolina Sugay','Davivienda','Hannia','','','carolina.sugay@davivienda.cr','','Nuevo',0),
(79,'Liliana Ortega','Davivienda','Hannia','','','margarita.ortega@davivienda.cr','','Nuevo',0),
(80,'—','Aivema / Expomovil','Hannia','','','aivemaorg@aivemacr.com','Propuesta estratégica para potenciar el impacto de EXPO Móvil','Propuesta',2),
(81,'Maryté Rodríguez','Vertice','Sofia','','8365-1616','maryrodriguezf.12@hotmail.com','','Nuevo',0),
(82,'Faby Barquero','ACESORA DE VENTAS','Hannia','','8603-1813','sfabiola_01@hotmail.com','','Nuevo',0),
(83,'Maria José Mongalo','Creaciones OSWE','Sofia','','6009-7610','mongaloyen13@gmail.com','','Nuevo',0),
(84,'Adriana Navarro','Nutrelight','Hannia','','8815-1722','anavarro@nutrelight.com','','Nuevo',0),
(85,'Luis Rojas','IFE','Sofia','','8818-5148','lroch_07@hotmail.com','','Nuevo',0),
(86,'Olman Chacon','Instituto Tecnológico CR','Hannia','','8821-2173','omitacha@live.com','','Nuevo',0),
(87,'Bernal Castro','Bufete Castro','Sofia','','8811-8840','bernalcastro22@hotmail.com','','Nuevo',0),
(88,'Johan Villamil','Crcasas CR','Hannia','','8301-1000','jvillamil@grupocrcasas.com','','Nuevo',0),
(89,'Pedro Sosa','Cosvic','Sofia','','7151-5335','eliaspedrososa@gmail.com','','Nuevo',0),
(90,'Thomas Madriz','Los Cocos Locos CR','Sofia','','7169-8649','Thomascocoloqueandotamarindo@gmail.com','','Nuevo',0),
(91,'Fabiola Arce','Registro Cinco','Hannia','','8597-7614','farvinsa@hotmail.com','','Nuevo',0),
(92,'Jorge Cruz','Market One','Sofia','','7170-3852','jorgecruz.vega@gmail.com','','Nuevo',0),
(93,'—','Rethorica Creativa','Sofia','','7106-6230','yoeova77@gmail.com','','Nuevo',0),
(94,'Cindy Villar','Informacion','Hannia','','7290-9650','villarcindy17@gmail.com','','Nuevo',0),
(95,'Danny','Fullights Films','Sofia','','8619-2349','dfbteciluminacion@hotmail.com','','Nuevo',0),
(96,'Domeik Montes','Instituto Cariay','Hannia','','8971-3140','dmontes@cariay.com','','Nuevo',0),
(97,'Fabio Aguilera','UJPII','Sofia','','7294-9628','fabio.aguilera@ujpii.ac.cr','','Nuevo',0),
(98,'Dr. Medskin','AESTHETIC MEDICAL','Hannia','','7281-1221','estebanhc@gmail.com','','Nuevo',0),
(99,'Jorge Ardon','Liga de Futsal CR','Sofia','','7128-2101','jorge.ardon.e@gmail.com','','Nuevo',0),
(100,'Bayron Campos','Construccion','Hannia','','7176-5732','byroncamposguerrero208@gmail.com','','Nuevo',0),
(101,'Andres Espinoza','La Reina','Sofia','','8887-7768','gerardoan_@hotmail.com','','Nuevo',0),
(102,'Cés Valdivia','Nana Marketing','Hannia','','61064653','cesvaldivia@outlook.com','','Nuevo',0),
(103,'Will Mota','Urban Experience CR','Sofia','','83882345','will.mm01@gmail.com','','Nuevo',0),
(104,'Dani Rodriguez','Danie','Hannia','','86500362','danirocampos@gmail.com','','Nuevo',0),
(105,'Javier Morales','Javier Morales','Sofia','','71585849','javiermoralescespedes@gmail.com','','Nuevo',0),
(106,'Daniela Ruiz','Daniela Ruiz','Sofia','','89639507','','','Nuevo',0);

-- Müşteri takip linki (15 Aralık 2026'da canlı veritabanına uygulandı).
-- Yeniden kurulumda kurulum.sql'den sonra SQL Editor'de çalıştır.

-- Her kayda tahmin edilemez bir takip anahtarı.
create or replace function public.yeni_takip_anahtari()
returns text language sql volatile set search_path = ''
as $$ select translate(encode(extensions.gen_random_bytes(12), 'base64'), '+/', '-_') $$;

alter table public.kayitlar add column if not exists takip text;
update public.kayitlar set takip = public.yeni_takip_anahtari() where takip is null;

-- Uygulama bu sütunu hiç göndermez; yeni satırda anahtarı veritabanı üretir,
-- güncellemede eski anahtar korunur (link değişmez).
create or replace function public.kayitlar_takip_koru()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.takip is null then
    new.takip := old.takip;
  end if;
  if new.takip is null then
    new.takip := public.yeni_takip_anahtari();
  end if;
  return new;
end $$;

drop trigger if exists kayitlar_takip on public.kayitlar;
create trigger kayitlar_takip before insert or update on public.kayitlar
  for each row execute function public.kayitlar_takip_koru();

alter table public.kayitlar alter column takip set not null;
create unique index if not exists kayitlar_takip_key on public.kayitlar (takip);

-- takip.html yalnızca bu fonksiyonu çağırır: tek bir anahtar için cihaz, durum ve
-- tarihleri döner. Müşteri adı, telefonu, IMEI, arıza, ücret ve notlar dönmez.
-- Tablonun kendi erişim kuralları değişmez.
create or replace function public.takip_durumu(anahtar text)
returns json language sql stable security definer set search_path = ''
as $$
  select json_build_object(
    'no',        r.id,
    'cihaz',     nullif(trim(concat_ws(' ', r.veri->>'deviceBrand', r.veri->>'deviceModel')), ''),
    'durum',     r.veri->>'status',
    'alindi',    r.veri->>'createdAt',
    'guncelleme',r.veri->>'updatedAt',
    'teslim',    r.veri->>'deliveredAt',
    'dukkan',    (select a.veri->>'shopName' from public.kayitlar a where a.tur = 'ayarlar' limit 1),
    'telefon',   (select nullif(a.veri->>'msgPhone', '') from public.kayitlar a where a.tur = 'ayarlar' limit 1)
  )
  from public.kayitlar r
  where r.tur = 'kayit' and length(anahtar) >= 16 and r.takip = anahtar
  limit 1
$$;

revoke all on function public.takip_durumu(text) from public;
grant execute on function public.takip_durumu(text) to anon, authenticated;
revoke all on function public.yeni_takip_anahtari() from public, anon;
-- Kaydederken tetikleyici bu fonksiyonu dükkan hesabıyla çağırır; bu yetki olmazsa kayıt kaydedilmez.
grant execute on function public.yeni_takip_anahtari() to authenticated;
revoke all on function public.kayitlar_takip_koru() from public, anon, authenticated;

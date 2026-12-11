-- Tamirhane veritabanı kurulumu. Supabase panelinde SQL Editor'e yapıştırıp Run'a bas.
-- Önce aşağıdaki DUKKAN_EPOSTASI yazan yeri, Authentication > Users bölümünde
-- oluşturduğun dükkan hesabının e-postasıyla değiştir (tırnaklar kalsın).

create table if not exists public.kayitlar (
  id          text primary key,
  tur         text not null check (tur in ('ayarlar', 'kayit', 'cop')),
  veri        jsonb not null,
  guncelleme  timestamptz not null default now()
);

alter table public.kayitlar enable row level security;

-- Kayıtları yalnızca dükkan hesabıyla giriş yapan görebilir ve değiştirebilir.
drop policy if exists "dukkan hesabi" on public.kayitlar;
create policy "dukkan hesabi" on public.kayitlar
  for all to authenticated
  using ((auth.jwt() ->> 'email') = 'DUKKAN_EPOSTASI')
  with check ((auth.jwt() ->> 'email') = 'DUKKAN_EPOSTASI');

-- Proje kurulurken "Grant API access to new tables automatically" kapalıysa bu satır gerekli.
grant select, insert, update, delete on public.kayitlar to authenticated;

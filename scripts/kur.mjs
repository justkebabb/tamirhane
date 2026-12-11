// Merkez Bankası'nın günlük kur dosyasından doların döviz satış kurunu alıp
// kur.json'a yazar. GitHub Actions her iş günü çalıştırır (.github/workflows/kur.yml).
import { writeFileSync } from "node:fs";

const URL = "https://www.tcmb.gov.tr/kurlar/today.xml";

export function parseTcmb(xml) {
  const tarih = (xml.match(/<Tarih_Date[^>]*\bTarih="([^"]+)"/) || [])[1] || "";
  const block = (xml.match(/<Currency[^>]*\bKod="USD"[^>]*>([\s\S]*?)<\/Currency>/) || [])[1];
  if (!block) throw new Error("USD bulunamadı");
  const num = (tag) => {
    const m = block.match(new RegExp("<" + tag + ">\\s*([0-9.,]+)\\s*</" + tag + ">"));
    return m ? Number(m[1].replace(",", ".")) : NaN;
  };
  const usd = num("ForexSelling"), usdAlis = num("ForexBuying");
  if (!(usd > 0)) throw new Error("Kur okunamadı");
  return { usd, usdAlis: usdAlis > 0 ? usdAlis : null, tarih, kaynak: "TCMB döviz satış", alindi: new Date().toISOString() };
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const res = await fetch(URL, { headers: { "User-Agent": "tamirhane-kur" } });
  if (!res.ok) throw new Error("TCMB yanıt vermedi: " + res.status);
  const kur = parseTcmb(await res.text());
  writeFileSync("kur.json", JSON.stringify(kur, null, 2) + "\n");
  console.log("USD", kur.usd, kur.tarih);
}

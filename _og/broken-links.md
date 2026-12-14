# Odstranené odkazy (rozbité na strane farmy)

Tyto odkazy byly z mapy odebrány, protože návštěvníka posílaly do chyby.
Farmy zůstávají na mapě — jen se k nim nakupuje jinou cestou (telefon, e-mail,
Facebook, trhy, Scuk/Košík). Až farma svůj web opraví, odkaz sem vraťte.

| Farma | Pole | Odstraněný odkaz | Důvod | Zkontrolováno |
|---|---|---|---|---|
| BioKosař (`biokosar`) | website | https://www.biokosar.cz/ | SSL certifikát vypršel 26. 5. 2021 → prohlížeč zobrazí bezpečnostní varování | 2026-12-14 |
| BioKosař (`biokosar`) | eshop | https://www.biokosar.cz/eshop-3/ | totéž | 2026-12-14 |
| Bogarovo hospodářství (`bogarovo`) | website | https://bogarovo.cz/ | HTTP 500, prázdná odpověď (i na www a http) | 2026-12-14 |
| Bogarovo hospodářství (`bogarovo`) | eshop | https://bogarovo.cz/cz/kontakty | totéž | 2026-12-14 |
| Ekofarma Babiny (`babiny`) | website | https://www.ekofarma-babiny.cz/ | nekonečné přesměrování na /rub-home_strana-1 | 2026-12-14 |
| Ekofarma Babiny (`babiny`) | eshop | https://www.ekofarma-babiny.cz/eshop_lang-1 | totéž | 2026-12-14 |

## Jak ověřit, že je web zase v pořádku

```
curl -s -o /dev/null -w '%{http_code}\n' -L https://www.biokosar.cz/
```

200 = v pořádku. Pozor: 16 farem běží na hostingu WEDOS, který automatické
dotazy blokuje a vrací `455 Blocked` — to neznamená, že je web rozbitý.

# Season 10 Rio de Janeiro — case contract

"The Golden Star Flag" — EVERY BEAT TELLS THE TRUTH.

> **Review changes (2026-12-17, the case plans win over this contract):**
> Case 01 final is 4 cards (sticker → van → bench → opened; no cable cars).
> Kauã's photos are 9:40 and 9:45 AM (five minutes). Case 02 final is a
> picture choice "What happened on the bench?" (right = ev_swap), no SWAP
> tiles. Case 08: Leo's Saturday line is "SAT MORNING · WATER AT URCA HILL",
> said by Kauã in Case 08 (no Seu Zé, no 9:40); Leo's confession has no time.
> Case 09 final is a picture choice (our old tube / new tube / practice flag).
> Case 10 final is a number entry: bags go in 30 minutes before 4:00 PM →
> 0330; Case 11 opens at 3:30 PM. Case 12 SAMBA letters are the shirts of
> five drum kids who arrive one by one (no stickers).
> **Codex review fixes (2026-12-17, second pass; the case plans win):**
> Poster photo **Saturday 10:00 AM** on top (the van leaves at 9:00). Our real
> tube has a **long white scratch** on its side (the new tube has none), so the
> swap is proved by more than a sticker (Case 01 M3, Case 02 M1: changes =
> lighter lid without sticker / scratch gone / paper under the bench; photos
> `photo_0940` / `photo_0945`, masked edits). The price sticker says **80
> reais**, its back is sticky and its **torn corner fits the wrong tube**.
> Rita: the buyer said **"I need it by Saturday!"**. School cards: **members
> AND helpers** have one (Case 03), printed **in Portuguese and English** for
> visitors (Case 08). Case 04 final pictures are Celeste's photos from
> Wednesday. Case 06 says only **"Bia did not buy the tube"** (e4 "Bia Did Not
> Buy It — Two Keys"; the two witnesses are offered and accepted). Case 07
> final: **Kauã saw the flag box full at 3:00 PM** when Tião got his drum; Tia Lu drove Bia
> from the kiosk at 3:00 PM to Ipanema, where Bruno saw her from 3:20 PM (Tião lends the flag at 3:15 PM). Case 08: Rita recognises Leo from Kauã's photo;
> Celeste saw Leo photograph at the hall on Friday; Kauã's next photo (9:41, not the Case 02 9:40 picture)
> shows Leo in the kiosk window; "We found no flag here. What about his bag?".
> Case 09: **first Corcovado train 8:00 AM** (no sunrise); Ana is only the
> **Tijuca forest ranger** (no cousin, not at the Botanical Garden, no
> brother); the tripod is explained; c1 NO BAG IN THE MUD; M3 = Sofia's
> enlarged train photos (Lúcio saw the zip open a little) showing our lid on a
> long blue tube; e3 Sofia's Photo; e4 Our Tube Is in the Long Black Bag (the
> flag inside stays a question). Case 10: Leo's **job sheet** pinned to his
> permit; **Kauã** hears "Tomorrow, 11:00 PM, at the parade. **Bring the money.
> I will bring the old flag.**"; the bag rule is the **match organiser's rules on the back of Leo's job sheet** (Kauã's photo);
> e2 What Kauã Heard. Case 11: Celeste calls the stadium, guard Sérgio helps;
> "cameras only by the field"; ticket 18 or bag 18 both answer "not mine"; the
> bag 18 card is the zip close-up shown at the discovery. Case 12 M2: **hold the
> flag the right way up** (no copies); c2 THE RIGHT WAY UP; floats covered in
> the place picture; ending "The buyer will never get our star."
The people, places and acts are in `season.plan.json`; the base pictures in
`planning/assets_base.json`. This file fixes what each case **gives** (clues
`<caseId>_c1..c3`, one per mission m1..m3 in that order, and evidence
`<caseId>_e1..e4`, e4 from the final), what it **takes**, and **why each
mission and case follows from the one before**, so cases written apart fit
together. Titles and wording may be improved; facts, ids, places and puzzle
kinds may not change. If a fact must change, stop and report it to the lead.

## Standing rules (the user, every season) + the CEO's new rules

1. **No logic dead ends.** Every answer is fully deducible from what this
   case shows (letter, people, pictures, cards) plus cards of this case or
   the case just before. Walk every mission as a child (7–10): what do I see,
   what do I do, why is the answer the only one?
2. **Clue distance ≤ 1 case** (`clue_too_far` is an ERROR). A fact needed
   later is said again by that case itself (a person repeats it, a new card).
3. **Rookie English** (the plan's text is Rookie): at most **10 words a
   sentence** (times like 9:40 count as one word), letters under **80
   words**; options, captions, summaries, talk lines count. Everyday words.
4. **Glossary covers the screen**: one lower-case word → Korean; base forms
   (the game finds plural, -ed, -ing, -ly); irregular forms on screen get their
   own entry (saw, took, left, went, put, hid, lay, told, gave, bought, sold,
   found, said, kept, came, ran, stood, wore, knew, rode ...); **no hyphenated
   keys**; Portuguese words used (obrigada, nossa, bora, açaí, samba, carioca,
   tamborim ...) each have an entry.
5. **Rio's real culture in the play** (said in a line, a clue or a puzzle):
   what the case table below names. Respectful: Morro da Estrela is a proud,
   musical hillside community of families and kids; no crime, no danger, no
   poverty jokes. Christ the Redeemer is shown with respect (no puzzle props
   on the statue itself).
6. **Every evidence card is drawn**: each `<caseId>_eN` has its own asset
   (subject = the evidence id, one asset per card, object/document 1024x1024,
   `stylePreset: object`). Base pictures already planned (do not add again):
   `objects/golden_star_flag.webp` (subject s10_ep01_e1),
   `objects/practice_flag.webp` (s10_ep01_e2), `objects/tube_no_sticker.webp`
   (s10_ep01_e3), and non-evidence references `objects/tube_with_sticker.webp`,
   `objects/tripod_bag.webp`. Clue cards stay word cards.
7. **A different place, a different picture**: each mission's `placeId` is one
   of its case's places below; one placeId = one `play.location` name; a
   talk's background is its own place picture.
8. **Hands-on mix**: the kinds in the table are fixed (24 of 36 missions
   hands-on = 67%). Do not swap a hands-on kind for a reading kind.
9. **Blank = answer length** (`play.prompt` has one `_` per letter), and every
   lens mission (`lens_inspect_word`) has a `labelPicture` close-up (its own
   asset or an existing evidence picture that shows the label).
10. **CEO, after Sydney**: one clear reasoning path per mission; day words
    never mislead (say "on Thursday", "eight days before the parade" plainly;
    never "last week" / "next Sunday"); times always as 9:40 AM / 5:00 PM in
    text; a number_entry time is HHMM of the 12-hour time written in the text
    (5:00 PM → 0500) and the question says so ("Type four numbers. 9:40 is
    0940."). Avoid number answers that are times when you can.
11. **CEO, new**: the causal link between missions and between cases must be
    clear to a child: every mission's `story` (or its `talk.before`) says
    **why we are here now** — what the previous mission found that leads
    here; every final's transition says where the next case goes and why. No
    coincidence carries the plot; the detective never "just knows".
12. **Lessons**: `evidence_talk` speaker must be a season character (charId);
    `record_mismatch` and `timeline_board` cannot be a final; late talks
    (Case 06 on) use `offered` cards (2–3) on every present; never write a
    count of things in a scene picture into the text (no "ten shelves");
    white things on white get a dark outline in prompts; a picture choice's
    right picture differs from the wrong ones only by what the words say; a
    mission's place picture is never its right answer; name double-meaning
    words plainly.

## Fixed facts (never change)

- **Estrela do Morro** (made up): the samba school of **Morro da Estrela**, a
  hillside community of colourful houses above Botafogo with a view of
  Sugarloaf. Colours **blue and white**. Its hall has a big **gold star**
  painted on the wall. Carnival parade: **Carnival Sunday, 11:00 PM, at the
  Sambadrome**. Case 01 is on **Saturday, eight days before the parade**.
- **The Golden Star flag** (1958): **royal-blue silk**, a big **gold
  five-point star sewn with gold thread** in the middle, a **white wavy line**
  under the star (the sea), a small **red heart patch** sewn in the **bottom
  right corner** (mended in 1990). Celeste's mother sewed it. Heavy. The
  flag bearer (porta-bandeira) **Bia** carries it at the parade.
- **The practice flag**: the same blue; the star and wave are **printed** (flat
  paint; under a lens, **tiny dots**, no thread); **no heart patch**; light. It
  lives in a **long blue box on the top shelf of the costume room**. Two keys
  open the costume room: **Bia's** and **Mestre Tião's** (on his whistle cord).
- **The flag tube**: a long **royal-blue tube**, **black strap**, a round
  **lid with a tiny lock** (the key: on Celeste's ribbon). On **Friday at
  9:00 PM** at the hall, Bia stuck a **small gold star sticker** on the lid
  "for luck"; Celeste locked the real flag inside. The **second tube** (Leo's):
  the same kind, new, **lid a lighter blue, no sticker**; it came from **Casa
  Folia**, whose **price sticker** Leo peeled off and dropped under the bench.
- **Wednesday 7:00 PM** poster meeting at the hall: Celeste, Bia, Tião, Leo
  plan "**Saturday 10:00 AM: the poster photo with the real flag on top of
  Sugarloaf**". Only these four knew.
- **Thursday 3:15 PM** (Kauã saw the box full at 3:00): Leo asks Tião for the practice flag "to test the light
  for the poster. A surprise! Don't tell Bia." Tião opens the costume room with
  his key and gives it (Tião's secret, told in Case 08).
- **Thursday 4:00 PM**: Leo photographs the practice flag on the **Selarón
  Steps** ("my favourite light"); **Dona Graça** (tile-magnet stall) and a
  **street painter, Seu Beto,** saw him: a man in a black cap with a long
  black bag and two cameras.
- **Thursday 5:00 PM**: Leo buys one long blue flag tube at **Casa Folia**
  (Saara market; **a big gold sun mask over the door**; owner **Dona
  Rita**), **cash**, and shows a **blue school card with a gold star and a
  little drum** (Estrela do Morro's card) for **10% off**. His card says
  **FRIEND** (members' cards say MEMBER; helpers' cards FRIEND; all printed in Portuguese and English for visitors); Rita did not read it. Casa Folia
  closes at **6:00 PM**.
- **Thursday 4:00–6:00 PM**: Bia teaches the free **kids' samba class on
  Ipanema beach by lifeguard post 9** (also on **Tuesdays**); Kauã is in it;
  lifeguard **Bruno** signs the class sheet; **Seu Chico** the iced-tea
  (mate) seller sees it every week. Ipanema → Saara: **40 minutes** by metro.
- **Saturday** (Case 01 day): 9:00 AM the team leaves the hall in Tião's van
  (tube on Bia's lap); 9:30 AM first cable car to **Urca Hill** (Celeste
  holds the tube); **9:35–9:50 AM** at Urca Hill everyone watches the
  **marmosets** at the railing; **the tube lies alone on the long bench by the
  kiosk**; at about 9:40 Leo goes to the kiosk "to buy water" (**Seu Zé**
  sells him water) and Bia walks past the bench to the bathroom; 9:50 AM Tião
  picks up the tube; second cable car; **10:00 AM at the top** Celeste opens
  it: the practice flag. Leo carries his **long black tripod bag** all day.
- **Kauã's photos** (his mum's old phone, of the marmosets, the bench in
  front): **9:40 AM** — the tube on the bench with the gold star sticker;
  **9:45 AM** — a tube on the bench with no sticker and a lighter lid.
- **Leo's long black tripod bag**: after Saturday it never opens; he uses a
  little pocket tripod. Inside: the school's real tube (gold star sticker
  still on it) with the real flag.
- **Leo's plan**: sell the flag to "**the buyer**" (never seen) on **Carnival
  Sunday at 11:00 PM at the Sambadrome**, while Estrela do Morro parades.
  **Saturday (the day before the parade)**: 9:00 AM a photo job in the
  **Botanical Garden** (his photo permit at the garden office lists his day:
  "9:00 AM Botanical Garden; 4:00 PM Maracanã, photos of the big match"); at
  4:00 PM he shoots the **big match at Maracanã** from beside the field.
  **Maracanã press rule**: photographers take **cameras only** onto the
  field; **every big bag goes to the bag room** with a numbered ticket.
  Leo's ticket: **number 18**.
- **Leo's FRIEND card**: Celeste gave it to him as the poster photographer.
- Final words (letters collected in the case's missions): Case 02 =
  **SWAP**, Case 08 = **FRIEND**, Case 12 = **SAMBA**.
- Duda says "Nossa!" (Wow!), "Tudo bem?" and "Obrigada!"; Tião says "Bora!"
  (Let's go!); Celeste calls the flag "minha estrela" (my star). Leo says
  "Smile!". Everybody may say "obrigado/obrigada".

## Calendar (say days plainly)

Saturday (8 days before the parade): Case 01 10:15 AM (top), Case 02 1:00 PM
(Urca Hill) · Sunday: 03 10:00 AM (Saara; the shop opens on Sunday before
Carnival), 04 7:00 PM (rehearsal) · Monday: 05 9:00 AM (Copacabana) ·
Tuesday: 06 4:00 PM (Ipanema, Bia's Tuesday class), sunset at Arpoador ·
Wednesday: 07 10:00 AM (Selarón Steps, new poster shoot) · Thursday: 08 3:00
PM (Santa Teresa) · Friday: 09 8:00 AM (Corcovado train, first train) ·
Saturday (the day before the parade): 10 9:00 AM (Botanical Garden), 11 4:00
PM (Maracanã) · Carnival Sunday: 12 10:00 PM (Sambadrome, parade 11:00 PM).
February is summer in Rio: hot sun, beaches, Carnival everywhere.

## Places per case (placeIds `s10_rio.<name>`, files `locations/<name>.webp`)

01 sugarloaf_summit · 02 urca_terrace · 03 casa_folia, saara_street ·
04 school_hall, costume_room · 05 copacabana_promenade, tia_lu_kiosk ·
06 ipanema_post9, arpoador_rock · 07 selaron_steps · 08 santa_teresa_tram,
leo_studio · 09 tijuca_train, redeemer_terrace · 10 royal_palms, lily_pond ·
11 maracana_gate, maracana_bag_room · 12 sambadrome_floats, sambadrome_avenue.

## Cases: kinds, what each mission does, and why it follows

Hands-on kinds: scene_explore_choose (E), dark_room_search (S),
trace_deduction (T), spot_difference (D), picture_choice (P),
order_sequence (O), timeline_board (TL), number_entry (N),
letter_tile_lock (L). Reading kinds: witness_compare (W), evidence_talk (ET),
lens_inspect_word (LW), record_mismatch (RM), text_choice (TC).

### Case 01 "Not Our Flag" — Saturday 10:15 AM, sugarloaf_summit (all)
Previous: the season opens (the poster photo on top of Sugarloaf; Celeste
opened the tube and cried out: "This is not my flag!").
- m1 **P** — why: Celeste says the flag is wrong; first learn the real one.
  Celeste's old photos of four blue flags; her words (gold star sewn with gold
  thread, white wave under it, red heart patch bottom right). Right = the
  base `golden_star_flag`; wrong: heart top left / no wave / no heart.
  → c1 THE REAL FLAG; e1 Celeste's Flag Photo (base picture).
- m2 **LW** — why: now look closely at the flag that was in the tube. Table
  at the top: the flag's corner (no heart), the lid (no gold sticker — Bia:
  "I put one on last night!" — say "on Friday night"), the star (match) →
  label close-up: tiny printed dots. Type **PRINTED**. → c2 THE PRACTICE
  FLAG (printed star, no heart: the school's own practice flag); e2 The
  Practice Flag (base picture).
- m3 **W** — why: our real tube had a sticker; this one has none, so the tube
  was changed on the way up. When was it out of our hands? Celeste, Tião,
  Leo (Bia stays with the flag). Pair: Celeste + Tião: "On the long bench at
  Urca Hill, while we watched the marmosets." Leo: "It was with us all the
  time! Smile!" (vague). then: Kauã's line or Tião: "from 9:35 to 9:50".
  → c3 ALONE ON THE BENCH AT URCA HILL; e3 The Wrong Tube (base
  `tube_no_sticker`).
- final **O** — the trip in order (Friday 9:00 PM sticker on the lid → 9:00
  AM van → 9:30 cable car → 9:35 bench at Urca Hill → 9:50 second cable car
  → 10:00 opened at the top). → e4 THE ONLY TIME: the tube lay alone on the
  bench at Urca Hill, 9:35 to 9:50 AM. Ending: Kauã says he took marmoset
  photos at Urca Hill all that time — the bench is in them!
To next: go down to Urca Hill and look at Kauã's photos and the bench.
Culture: Sugarloaf cable car, marmosets, the samba school, the poster for
Carnival, "Nossa!", "minha estrela".

### Case 02 "Marmosets at Urca Hill" — Saturday 1:00 PM, urca_terrace (all)
Takes: 01_e4 (bench 9:35–9:50), 01_c3, 01_e3.
- m1 **D** — why: Kauã's photos show the bench. Two photos 9:40 AM vs
  9:45 AM (before/after the same view; marmosets the same): changes = the
  gold star sticker gone; the lid a lighter blue; (one more small tube
  change, e.g. the strap's buckle). → c1 CHANGED BETWEEN 9:40 AND 9:45; e1
  Kauã's Bench Photos (`cases/case_02/bench_photos.webp`, the opening's
  piece).
- m2 **E** — why: someone put a new tube here; did they leave anything at the
  bench? Look round the terrace (bench, kiosk, railing with a "Please do not
  feed the marmosets" sign, bathroom door); the document = a **price
  sticker** stuck on a leaf under the bench: "CASA FOLIA · SAARA MARKET ·
  LONG BLUE FLAG TUBE · Find us under the big gold sun mask!"; choice:
  which shop front (gold sun mask ✓ / silver moon mask / gold feather fan).
  → c2 CASA FOLIA, SAARA MARKET; e2 The Price Sticker.
- m3 **W** — why: who walked near the bench between 9:40 and 9:45? Seu Zé
  (kiosk), guard Paulo, Kauã. Pair Zé + Paulo: "a young woman in a blue
  headscarf walked past the bench" (to the bathroom). Kauã: "I only looked at
  the marmosets!" then: Zé: "A man bought water from me then too. Many
  people walk here." (keeps it open, no name). → c3 A BLUE HEADSCARF BY THE
  BENCH; e3 The Kiosk Man's Words.
- final **L** SWAP (letters found in m1–m3) — "What happened at the bench?"
  → e4 IT WAS A SWAP: a second blue tube with the practice flag was put on
  the bench, and our tube was taken.
To next: the price sticker → Casa Folia at the Saara market, tomorrow
morning (Sunday). Culture: marmosets (do not feed them), açaí/fruit kiosk,
"obrigado".

### Case 03 "Under the Sun Mask" — Sunday 10:00 AM, casa_folia (+ saara_street)
Takes: 02_c2, 02_e2 (sticker), 02_e4.
- m1 **S** (casa_folia; a dim back room/storeroom of the shop is the search
  picture) — why: the sticker came from this shop; does it sell the same
  tube? Rita's note (where things are: tubes ON the top shelf, price stickers
  IN the red tin, the sales book UNDER the counter ...). → c1 THE SAME TUBE
  (same lid, same price sticker); e1 A New Blue Tube (its own picture).
- m2 **W** (casa_folia) — why: the sales book shows one blue tube sold this
  week; who bought it? Rita, her nephew Davi, a costume maker Dona Neide.
  Pair: "On Thursday at 5:00 PM. Paid cash. Showed a school card for 10%
  off." then: Davi: "The card was blue, with a gold star and a little drum."
  → c2 THURSDAY, 5:00 PM, A SCHOOL CARD; e2 Rita's Sales Book.
- m3 **P** (saara_street) — why: which school's card? Samba schools' cards
  shown on the street's poster wall (Duda: every school has its own): blue +
  gold star + drum ✓ / blue + gold star + crown / blue + silver star + drum /
  white + gold shell + drum. Told apart by Davi's words only. → c3 AN
  ESTRELA DO MORRO CARD; e3 The School Card (picture of the card, no text).
- final **TC** — "Who bought the second tube?" ✓ someone of Estrela do
  Morro, on Thursday, before the trip / ✗ a tourist by chance (a tourist has
  no school card) / ✗ a marmoset (they cannot buy!) / ✗ Rita. → e4
  PLANNED BY SOMEONE OF THE SCHOOL.
To next: back to the school; tonight is rehearsal; and the practice flag
lives in the school's costume room — who could take it out? Culture: Saara,
Carnival costumes, sequins, feathers, masks.

### Case 04 "Rehearsal Night" — Sunday 7:00 PM, school_hall + costume_room
Takes: 03_e4, 03_c3. Re-says itself: the flag in the tube was the practice
flag (Celeste brings it in), and Zé saw a blue headscarf by the bench (Duda
reads it from her notes).
- m1 **S** (costume_room) — why: the practice flag lives here; is it still
  here? Bia's note of where her things are (her practice flag IN the long
  blue box ON the top shelf; her blue headscarf ON the hook; shoes UNDER the
  bench ...). The box is **empty**. Bia: "It was here on Wednesday!" → c1
  THE BOX IS EMPTY; e1 The Empty Blue Box (`cases/case_04/empty_box.webp`,
  an opening piece).
- m2 **W** (school_hall) — why: whoever planned it knew the flag would go up
  Sugarloaf on Saturday. Who knew? Celeste, Tião, Kauã. Pair Celeste + Tião:
  "We planned the poster on Wednesday night: me, Bia, Tião and Leo." Kauã:
  "I heard on Saturday morning!" then: Kauã: "Bia once said: 'I wish this
  heavy old flag would just disappear!'" → c2 ONLY FOUR KNEW; e2
  Wednesday's Poster Plan.
- m3 **TL** (school_hall) — why: put the plan together: Wednesday 7:00 PM
  meeting; Thursday 5:00 PM tube bought; Friday 9:00 PM sticker; Saturday
  9:40 AM sticker on the bench; 9:45 AM swapped. Fixed cards with anchors;
  relations from the letter ("The tube was bought one day after the
  meeting" ...). → c3 THE PLAN STARTED ON WEDNESDAY.
- final **P** — "Which person do these three clues point to?" (a blue
  headscarf by the bench; her practice flag; her words) — four portraits
  of the four who knew, names hidden (Bia ✓, Celeste, Tião, Leo); told apart
  by the headscarf in words. Note in play: pointing to is not proof. → e4
  BIA MUST ANSWER QUESTIONS (picture: her blue headscarf on the hook).
To next: Celeste: "Bia works mornings at her aunt's açaí kiosk in
Copacabana. Go tomorrow." Culture: the samba school hall, the drum group
(bateria), the paradinha (all drums stop at the whistle), the flag bearer.

### Case 05 "Waves on the Sidewalk" — Monday 9:00 AM, copacabana_promenade + tia_lu_kiosk
Takes: 04_e4, 04_e1, 04_e2.
- m1 **E** (copacabana_promenade) — why: find Bia's aunt's kiosk. Look round
  the promenade (the black and white wave sidewalk, kiosks, volleyball,
  lifeguard post); the document = Tia Lu's flyer on a palm tree ("Tia Lu's
  Açaí — the kiosk with the green roof and the big wooden spoon"); choose
  the kiosk (green roof + wooden spoon ✓ / green roof, no spoon / yellow
  roof + spoon). → c1 TIA LU'S KIOSK; e1 Tia Lu's Flyer.
- m2 **ET** speaker bia_rocha (tia_lu_kiosk) — why: ask Bia about the three
  clues. Present the empty box → "My box? It was full on Wednesday!";
  present the poster plan → "Yes, I knew."; present her words → "The old flag
  is heavy, but I love it!" She says: "At Urca I went to the bathroom. And on
  Thursday from 4:00 to 6:00 PM I teach the kids' samba class at Ipanema, by
  lifeguard post 9." → c2 BIA'S STORY; e2 Bia's Story.
- m3 **O** (tia_lu_kiosk) — why: does her story fit the shop's sale? Put
  Thursday in order: 3:00 PM Bia leaves the kiosk; 4:00 PM class starts;
  5:00 PM the tube is sold at Casa Folia; 6:00 PM class ends; 6:00 PM Casa
  Folia closes. (Casa Folia's 5:00 PM and closing time are said again here
  by Duda from Rita's book.) → c3 THE SALE WAS IN THE MIDDLE OF HER CLASS.
- final **TC** — "What must we check now?" ✓ that Bia was at Ipanema on
  Thursday at 5:00 PM (ask the lifeguard and the kids) / ✗ the açaí /
  ✗ the marmosets / ✗ Bia's headscarf colour. → e4 CHECK THE IPANEMA CLASS.
To next: Bia: "I teach again tomorrow, Tuesday, at 4:00. Come and ask
everyone." Culture: Copacabana's wave sidewalk, açaí bowls, coconut water,
beach volleyball.

### Case 06 "Samba on Ipanema Beach" — Tuesday 4:00 PM, ipanema_post9 + arpoador_rock
Takes: 05_e2, 05_c3, 05_e4.
- m1 **E** (ipanema_post9) — why: find the lifeguard who signs the class
  sheet. Look round the beach (towers, the mate seller, the dancing kids);
  document = the class sheet on the tower's door / Bia's note ("Post 9 has a
  red and yellow flag and a blue surfboard on its side"); choose the tower.
  → c1 LIFEGUARD POST 9; e1 The Class Sheet (Thursday: Kids' samba 4:00 to
  6:00 PM. Teacher: Bia. Signed: Bruno.).
- m2 **W** (ipanema_post9) — why: did people see Bia here on Thursday at
  5:00 PM? Bruno, Seu Chico (mate seller: "Mate! Limão!"), Kauã. Pair
  (two agree): "At 5:00 PM she was dancing right here with the kids." then:
  Kauã: "We danced until 6:00. Then we all ate corn." → c2 BIA WAS HERE AT
  5:00 PM; e2 Two Witnesses.
- m3 **N** (ipanema_post9) — why: could she still reach the shop? Metro
  Ipanema → Saara: 40 minutes; class ends 6:00 PM. "When is the earliest Bia
  could be at Casa Folia? Type four numbers. 6:00 is 0600." → **0640**; and
  the shop closed at 6:00. → c3 SHE COULD NOT BE AT THE SHOP; e3 The Metro
  Map card.
- final **ET** speaker bia_rocha (arpoador_rock, people clap the sunset) —
  why: tell Bia she is cleared and ask who else could take her practice flag.
  Presents use `offered` cards. She says: "Only two keys open my costume
  room: mine and Mestre Tião's. And tomorrow Tião's kids play at the Selarón
  Steps for the new poster." → e4 BIA IS CLEARED — TWO KEYS.
To next: ask Mestre Tião about his key at the Selarón Steps (tomorrow,
Wednesday). Culture: lifeguard posts, mate sellers, kids' samba, clapping
the sunset at Arpoador.

### Case 07 "The Steps of Many Tiles" — Wednesday 10:00 AM, selaron_steps (all)
Takes: 06_e4 (two keys), 06_c2.
Situation: Celeste agreed to a new poster with the practice flag (the real
one is lost); Leo chose the Selarón Steps ("my favourite light"); Tião's kids'
drum group plays; Leo is there with his long black bag.
- m1 **E** — why: find Tião in the crowd at the Steps and see the shoot.
  Look round (tiles from many countries, the drum kids, Graça's magnet
  stall, Beto's easel); document = Graça's stall note or a tile magnet card
  she hands out; choice: the tile the flag lay on today vs others? Keep the
  choice meaningful: "Graça: the man laid the blue flag on the step with the
  big yellow sun tile" → choose that step's picture. Writer's choice, as long
  as it leads to m2. → c1 THE SHOOT ON THE STEPS; e1 its own picture.
- m2 **W** — why: Graça cries "That blue flag again!" Who saw it before?
  Graça, Seu Beto, Tião. Pair Graça + Beto: "On Thursday at 4:00 PM a man
  photographed that flag here." Tião: "Me? I was drumming!" (nervous). then:
  Beto: "He had a long black bag and a black cap." → c2 THE PRACTICE FLAG
  WAS HERE ON THURSDAY; e2 Graça and Beto's Words.
- m3 **P** — why: which person did they see? By Beto's words (black cap,
  long black bag, two cameras): four people at the Steps today, names hidden
  (Leo ✓; Tião: white cap, whistle; a tourist: black cap, short backpack;
  Beto himself: paint box). → c3 THE MAN WITH THE LONG BLACK BAG.
- final **TC** — "Who had the practice flag on Thursday at 4:00 PM?" ✓ Leo /
  ✗ Bia (at Ipanema — said again here) / ✗ Graça / ✗ Tião (white cap). Leo
  laughs: "Thursday? I was at home all day!" → e4 LEO HAD THE PRACTICE
  FLAG ON THURSDAY.
To next: how did Leo get Bia's practice flag? Only two keys — Tião's! Leo
invites everyone to his studio in Santa Teresa tomorrow to see the poster.
Culture: Selarón Steps tiles, the drum group, Lapa.

### Case 08 "Tião's Secret" — Thursday 3:00 PM, santa_teresa_tram + leo_studio
Takes: 07_e4, 07_c2.
- m1 **ET** speaker tiao_alves (santa_teresa_tram, on the yellow tram up to
  Leo's studio) — why: only Tião's key could open the room for Leo. Present
  07_e4 (Leo had it Thursday) and the key (re-said: "two keys"). `offered`
  cards. Tião: "I gave it to Leo on Thursday at 3:15. He said: a surprise for
  the poster. Don't tell Bia." → c1 TIÃO'S SECRET; e1 Tião's Words.
- m2 **S** (leo_studio; a dim corner of the studio is the search picture) —
  why: Leo shows the prints and goes to make coffee: "Make yourselves at
  home!" (he invited them; the search is of what lies in view). Duda's/Leo's
  note of where things are: the Casa Folia **receipt** (Thursday 5:00 PM,
  one long blue flag tube, cash, 10% FRIEND card), his **FRIEND card** ON
  the desk ... the long black bag is NOT here (he carries it). → c2 THE CASA
  FOLIA RECEIPT; e2 The Receipt.
- m3 **RM** (leo_studio) — why: Leo said "home all day on Thursday". Two
  records of Leo's week: "What Leo says" vs "What we found" (Wednesday 7:00
  PM meeting / Thursday / Friday 9:00 PM / Saturday 9:40 AM ...). Exactly one
  pair disagrees: Thursday. → c3 LEO'S THURSDAY DOES NOT MATCH; e3 Leo's
  FRIEND Card.
- final **L** FRIEND — "Which card did the buyer show?" letters from m1–m3.
  → e4 THE FRIEND OF THE SCHOOL PLANNED IT (Leo took the practice flag,
  bought the tube, swapped them at Urca — he went to the kiosk by the bench at
  9:40, Kauã/Celeste say it again here).
Act 2 ends: Leo did it. But the flag is not in his studio; Leo laughs: "No
proof! Smile!" Where is it? The one thing he never puts down: his long black
bag. He takes the first train to Christ the Redeemer tomorrow.
Culture: the yellow tram (bondinho), Santa Teresa's artists.

### Case 09 "Above the Clouds" — Friday 6:00 AM, tijuca_train + redeemer_terrace
Takes: 08_e4, 08_c2. New: Ana Lima (Tijuca forest ranger, no relative) meets the
train with the team to help watch Leo.
- m1 **T** (tijuca_train) — why: Leo took the early train through the forest;
  did he open his bag on the way? At the forest stop, traces (his pocket
  tripod's three marks in the mud, a lens cap, toucan feather near ... ) →
  the one place they all point to: where he stood with the bag ON his back
  (never set down). Writer designs so the answer place is clear. → c1 HE
  NO BAG IN THE MUD (only this mud).
- m2 **W** (redeemer_terrace) — why: at the top, did anyone see inside the
  bag? Ana, the train guard Seu Lúcio, a tourist. Pair: "He never opened the
  long bag. He used a little tripod from his pocket." then: Ana: "The bag is
  longer than any tripod." → c2 THE BAG NEVER OPENS.
- m3 **P** (redeemer_terrace) — why: Lúcio (M2 then) saw Leo's zip open a
  little, something blue inside; Sofia rode that train and took photos. Four
  of her photos, enlarged on one bag each (same framing): long black bag +
  blue lid with gold star on a long blue tube ✓ / long black bag + black
  tripod legs / long black bag + blue umbrella / red backpack + blue bottle
  with a gold star. → c3 OUR TUBE IS IN HIS BAG; e3 Sofia's Photo (zip_star).
- final **P** — "What is inside Leo's long black bag?" ✓ our old tube with the
  star sticker / ✗ the new tube (Celeste has it) / ✗ the practice flag
  (Celeste has it). → e4 OUR TUBE IS IN THE LONG BLACK BAG (is the flag inside?
  a question until Case 11). Nobody may open a private bag without its owner.
To next: Leo, leaving: "Tomorrow, the Botanical Garden!" The team goes too.
Culture: the red Corcovado train (opens 8:00 AM), Tijuca rainforest (toucans,
marmosets), Christ the Redeemer (respectfully, the open arms over the city).

### Case 10 "Palms and Giant Lilies" — Saturday 9:00 AM, royal_palms + lily_pond
Takes: 09_e4, 09_c2.
- m1 **E** (royal_palms) — why: Leo said he shoots the garden today. The
  garden office pins every photo permit on its board; Leo pinned his **job
  sheet** to his ("9:00 AM Botanical Garden; 4:00 PM Maracanã, photos of the
  big match"); Duda: Maracanã is the big round football stadium; choose the
  stadium picture. → c1 LEO'S DAY; e1 Leo's Job Sheet.
- m2 **ET** speaker kaua_silva (lily_pond) — why: Kauã followed Leo to the
  pond (kids are not noticed). `offered` cards. He heard Leo on the phone:
  "Tomorrow at 11:00 PM, at the parade. Bring the money. I will bring the old
  flag." The bag rule is the match organiser's, on the back of Leo's job sheet ("Photographers go in
  with cameras only. Every big bag goes to the bag room."). → c2 THE CALL AND
  THE BAG RULE; e2 What Kauã Heard.
- m3 **O** (lily_pond) — Leo's plan in order: Friday 9:30 AM Christ the
  Redeemer; 9:00 AM garden; 4:00 PM Maracanã, photos of the match; Sunday 11:00 PM
  parade, the buyer brings money (✗ "Leo opens his bag at the pond").
  → c3 ONE TIME WITHOUT THE BAG.
- final **N** — the match rules on the job sheet: big bags go in 30 minutes before work; job sheet
  4:00 PM → **0330**. → e4 TODAY AT MARACANÃ.
To next: Duda calls Celeste; Celeste calls the stadium and a guard (Sérgio)
will help. Culture: royal palms, giant water lilies, football in Rio.

### Case 11 "The Big Match" — Saturday 4:00 PM, maracana_gate + maracana_bag_room
Takes: 10_e4, 10_e2.
- m1 **E** (maracana_gate) — why: find the bag room by the rules board at the
  press gate; look round the gate (fans, flags, the board); document = the
  press rules ("Cameras only by the field. All big bags: bag room, under
  stand B, the blue door."); choose the door (blue door with bag sign ✓ ...,
  told apart by the words). → c1 THE BAG ROOM RULE; e1 The Press Rules.
- m2 **W** (maracana_bag_room) — why: which bag is Leo's? Marta (bag room
  staff), a TV camerawoman, the stadium guard Sérgio. Pair: "The man with
  two cameras left a long black bag: ticket 18." → c2 TICKET 18; e2 Ticket
  18 (picture, no number drawn).
- m3 **S** (maracana_bag_room; the dim shelves are the search picture) —
  why: find bag 18 by Marta's lines (ON the top shelf, NEXT TO the red
  drum case, UNDER the clock ...). → c3 BAG 18 FOUND; e3 Bag 18.
- final **ET** speaker leo_vidal (maracana_bag_room, after the match, with
  the guard and Celeste) — `offered` cards: show bag 18 or ticket 18 / What Kauã Heard (the
  call) / the press rule → Leo opens it: our tube with the gold star sticker;
  he confesses (the buyer, the gallery, the swap at Urca at 9:40 by the kiosk).
  → e4 Leo's Confession.
To next: the parade is tomorrow night; is the flag safe and real?
Culture: Maracanã, the big match, fans' songs.

### Case 12 "The Golden Star Parades" — Carnival Sunday 10:00 PM, sambadrome_floats + sambadrome_avenue
Takes: 11_e4, 11_c3.
- m1 **E** (sambadrome_floats) — why: find Celeste and Bia among the floats
  before the parade (by Duda's description: the float with the gold star and
  blue waves; the baianas in white; Bia in blue). Document = Celeste's note.
  → c1 READY TO PARADE.
- m2 **P** (sambadrome_floats) — why: Celeste wants to be sure before Bia
  carries it: in the tube are the real flag; Leo's bag also held a cheap
  copy for the buyer? NO — keep it simple: Celeste lays out the real flag,
  the practice flag and two flags of other schools' practice: which is the
  Golden Star? (her words again: sewn gold star, white wave, red heart bottom
  right). Right picture = base `golden_star_flag`. → c2 THE REAL FLAG.
- m3 **O** (sambadrome_floats) — the whole story in order (Wednesday meeting →
  Thursday practice flag → Thursday tube → Saturday swap at Urca → bag →
  Maracanã). → c3 THE WHOLE STORY.
- final **L** SAMBA (sambadrome_avenue) — letters from m1–m3; Bia dances with
  the Golden Star flag. → e4 SAMBA (picture: Bia with the flag on the
  avenue).
Ending: the school parades; the buyer never gets the flag; Leo does not
sell anything; Bia and Tião make up; Kauã plays his tamborim. Culture:
the Sambadrome, floats, baianas, the flag bearer, the drums.

## Ids and gives (summary)

| id | must say |
|---|---|
| 01_c1/c2/c3 | THE REAL FLAG · THE PRACTICE FLAG (PRINTED) · ALONE ON THE BENCH AT URCA HILL |
| 01_e1..e4 | Celeste's Flag Photo · The Practice Flag · The Wrong Tube · The Only Time (9:35–9:50 AM) |
| 02_c1..c3 | CHANGED BETWEEN 9:40 AND 9:45 · CASA FOLIA, SAARA MARKET · A BLUE HEADSCARF BY THE BENCH |
| 02_e1..e4 | Kauã's Bench Photos · The Price Sticker · The Kiosk Man's Words · It Was a Swap |
| 03_c1..c3 | THE SAME TUBE · THURSDAY 5:00 PM, A SCHOOL CARD · AN ESTRELA DO MORRO CARD |
| 03_e1..e4 | A New Blue Tube · Rita's Sales Book · The School Card · Planned by Someone Close to the School |
| 04_c1..c3 | THE BOX IS EMPTY · ONLY FOUR KNEW · THE PLAN STARTED ON WEDNESDAY |
| 04_e1..e4 | The Empty Blue Box · Wednesday's Poster Plan · (writer) · Bia Must Answer Questions |
| 05_c1..c3 | TIA LU'S KIOSK · BIA'S STORY · THE SALE WAS IN HER CLASS |
| 05_e1..e4 | Tia Lu's Flyer · Bia's Story · (writer) · Check the Ipanema Class |
| 06_c1..c3 | LIFEGUARD POST 9 · BIA WAS HERE AT 5:00 PM · SHE COULD NOT BE AT THE SHOP |
| 06_e1..e4 | The Class Sheet · Two Witnesses · The Metro Map · Bia Did Not Buy It — Two Keys |
| 07_c1..c3 | THE SHOOT ON THE STEPS · THE PRACTICE FLAG WAS HERE ON THURSDAY · THE MAN WITH THE LONG BLACK BAG |
| 07_e4 | Leo Had the Practice Flag on Thursday |
| 08_c1..c3 | TIÃO'S SECRET · THE CASA FOLIA RECEIPT · LEO'S THURSDAY DOES NOT MATCH |
| 08_e4 | The Friend of the School Planned It |
| 09_c1..c3 | NO BAG IN THE MUD · THE BAG NEVER OPENS · OUR TUBE IS IN HIS BAG |
| 09_e4 | Our Tube Is in the Long Black Bag |
| 10_c1..c3 | LEO'S DAY · THE CALL AND THE BAG RULE · ONE TIME WITHOUT THE BAG |
| 10_e4 | Today at Maracanã |
| 11_c1..c3 | THE BAG ROOM RULE · TICKET 18 · BAG 18 FOUND |
| 11_e4 | Leo's Confession |
| 12_c1..c3 | READY TO PARADE · THE RIGHT WAY UP · THE WHOLE STORY |
| 12_e4 | SAMBA |

Unlisted e1–e3 are the case's choice (a thing seen in the case). **Every
evidence card gets its own picture** (`ev_<name>` object/document,
1024x1024, `stylePreset: object`, subject = the evidence id) unless the
table names a base picture. Every case after Case 01 takes at least one clue
of the case before (`clueInputs`); never a clue of a case two or more back.

## Worked examples (copy the shapes, not the story)

Season 8 Sydney is the newest example of every kind:
`content_pipeline/seasons/s8_sydney/cases/…` — witness_compare s8_ep01 m1 ·
lens_inspect_word s8_ep01 m2 (with labelPicture) · picture_choice s8_ep01 m3
· number_entry s8_ep01 final · evidence_talk s8_ep02 m1 (offered cards:
s8_ep10 m2, s8_ep11 final) · trace_deduction s8_ep02 m2 · scene_explore_choose
s8_ep02 m3 · text_choice s8_ep03 final · record_mismatch s8_ep04 m2 ·
order_sequence s8_ep04 final · dark_room_search s8_ep07 m3 · spot_difference
s8_ep08 m3 · letter_tile_lock s8_ep08 final · timeline_board: Cairo or the
sandbox `test/sandbox/plans/s88_timeline/cases/s88_ep02/case.plan.json`.
Read the case plans and their `planning/assets_part_<caseId>.json`.

## Pictures for puzzles

Each case writer puts the case's new pictures (scene pictures for a look
round / search / traces / lens / compare / records, cut-outs, choice
pictures, extra witness portraits, evidence objects, lens close-ups) in
`planning/assets_part_<caseId>.json` as a JSON array of manifest entries
(the shape of `planning/assets_base.json` `assets[]`, `status: planned`,
`outputPath` under `assets/seasons/season_10_rio/`, `.webp`; scenes
1536x1024 `stylePreset: rio_scene`; objects 1024x1024 `object`; portraits
1024x1536 `character`; case pictures under `cases/case_NN/`; asset ids
`s10_rio.asset.cNN_<name>` or `s10_rio.asset.ev_<name>`). Already planned
(reuse, do not add): places `locations/<place>.webp`, portraits
`characters/<firstname>_base.webp` (duda, celeste, bia, tiao, leo, kaua,
ana), the five base objects. A one-case witness (Zé, Paulo, Rita, Davi,
Neide, Bruno, Chico, Graça, Beto, Lúcio, Marta, Sérgio, a tourist ...) gets a
portrait in your part (subject `s10_rio.<name>`). **No text in any
picture**: papers, signs, tickets and boards are blank; the game writes the
words. Find cut-outs need "plain flat pure white background … clear white
margin all round". Areas in pixels are where the prompt puts things; say in
the mission notes they are to be measured on the made picture.

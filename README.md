# NEON UNDERWORLD

A Godot 4, GDScript-only 3D open-world action-game foundation. This repository has been rebuilt as a **playable vertical slice**, rather than a collection of disconnected feature demonstrations.

## Playable in this build

- Third-person player movement, sprinting, jumping, camera look and touch movement controls.
- A 320m x 320m connected procedural city grid with a larger road network, collision-enabled building blocks, skyline lighting and outer-district wayfinding.
- Six district public spaces now have distinct gateway plazas, seating, planters, illuminated kiosks and neighborhood signage;
- New edge-of-city public realm: the Eastern Floodline waterfront boardwalk has three walkable piers, lighting and lookout points, while the West Greenway adds a long landscaped pedestrian park with tree groves and seating; named and generated residents are assigned to their nearest district and favor local destinations during their civic routine phase.
- A citywide faction-boss network across all six major districts: the Jade Emperor in Neon Market, Neon Jackal in Harbor Circuit, Chrome Saint in Glassline Financial, Iron Veil in the Old Quarter, and Skygarden Oracle in Skygarden Heights, plus their guards and enforcers. Each boss has a large health pool, a second combat phase and a major bounty. The Foundry Row territory is also contested by roaming crews and lieutenants; commander rally support, staggered attack timing, faction reputation consequences, melee combat, timed three-hit player combos, repeatable gang waves and rewards.
- Repeatable side contracts include advanced five- and eight-defeat combat challenges with career rewards.
- Waterfront story contracts extend the campaign around the three new estates: secure the Crownline properties, investigate a ghost yacht beneath the lagoon, and expose the last capo alliance. Completed arcs unlock entries in the F8 city-intelligence archive.
- Three further replayable story investigations extend the city-intelligence campaign: trace a stolen Skygarden solar relay, decode the Velvet Circuit event cipher, and stop the Iron Veil power-grid uprising. Each completed arc unlocks persistent F8 archive intelligence.
- Coordinated police radio searches, wanted-level containment formations, surveillance drone scan locks, and faster, harder-hitting robotic K9 pursuit units.
- A connected five-stage career mission chain, experience, levels, health, recovery, credits and faction reputation.
- An inventory and equipment catalog with visible clothing, hoverboard, jetpack, flying boots, exosuit and pulse-saber prototypes.
- Trainable Boxing, Kung Fu, Tibetan Flow, Saber, Capoeira and Muay Thai style ranks.
- Enterable clothing, technology, clinic, dojo, underground-exchange and player safehouse interiors; the safehouse is gated by a purchased property key and its bed restores health.
- Six additional enterable destinations beyond the central district: Pixel Palace Arcade, Afterhours Club, Turbo Works Garage, Night Market Food Hall, Future Forms Gallery and Skyline Rooftop Lounge. Each has its own interior layout, local NPC roles and an activity or reward loop. All six new destinations are also connected to CITY LINK transit stops.
- Player-owned Night Market Stall, Skyline Noodle Bar and Floodline Marina properties generate recurring in-game revenue every three minutes of active play; ownership, payout timer and completed payout cycles persist in saves. The marina is tied to Harbor Circuit demand and supports paid upgrades and staff.
- Owned business revenue responds to local territory influence: the Night Market Stall tracks Neon Market and Skyline Noodle Bar tracks Skygarden Heights, with demand scaling from 60% to 140% as players improve or neglect those districts.
- All six districts now run independent 60-second market-demand cycles, blending local territory influence with changing neighborhood activity; market conditions alter owned-business payouts, persist through saves, and can be checked in-game with the MARKET HUD button or M key. Press P to review owned businesses, upgrade levels, staffing, projected payouts and the live countdown to the next payout, lifetime business earnings and each property's projected revenue.
- A five-level wanted system, android patrol officers, robotic K9 response units and citywide wanted-alert billboards.
- Bosses now punish passive, continuously held guard with a clearly signaled guard-break strike; phase two applies greater pressure, encouraging timed dodges and varied defense.
- District capos now have signature area attacks with unique damage, radius, charge timing, cooldown and neon telegraph colors; the Jade Emperor, Neon Jackal, Chrome Saint, Skygarden Oracle and Iron Veil each use a different named ability.
- Ambient moving road traffic and aerial shuttles.
- CITY LINK now runs an autonomous tram loop between its stations, pauses for a three-second boarding window at each stop, charges only when the tram is physically present, and resumes its route after passenger drop-off.
- Police dispatch stages patrol units at distinct positions around the latest witness report, assigns interceptor/flank/perimeter/K9 roles, and uses role-specific widening search patterns when the player is out of sight.
- Dispatched officers display live role/radio labels that switch between pursuit, containment, and last-sighting search states.
- Occupation-specific resident routines now include repair work, medical check-ins, security scanning, customer service and teaching gestures, each with a dedicated idle animation selected by the resident's job.
- A rotating city weather system with clear skies, neon rain, electric storms, lightning flashes and industrial haze; GPU rain particles scale down on mobile. Wet weather now reduces car traction, steering authority and braking grip; storm conditions are more slippery, and vehicles update automatically as the city weather changes.
- A drivable car and pilotable VTOL with separate cameras, steering, boost and altitude control; touch controls now steer vehicles too.
- Vehicle exits now probe both sides and front/rear clearance with the player's collision shape, preventing routine exits into nearby walls or parked vehicles and providing a safe overhead fallback in tight spaces.
- On-screen Android-friendly movement, attack, jump, block, interact, equipment, boost and lift controls.
- Versioned save/load for career progression, equipment, citizen relationships and memories, player position and vehicle positions.
- Active companion combat: owned Drone Companions provide ranged support and Robotic K9 Companions engage nearby hostile crews; companion takedowns feed into the existing bounty, faction, and wanted systems.
- Live story HUD progression: the current chapter number and objective counter are shown alongside the mission brief.
- A scalable **2,000,000-resident city population** generated from deterministic resident identities. Desktop streaming now supports up to 112 nearby 3D residents and mobile supports up to 48, with distant residents remaining lightweight virtual identities. The city keeps only 18 hand-authored named residents plus up to 36 nearby streamed 3D residents active at once; distant residents remain lightweight virtual identities instead of thousands or millions of scene nodes. Generated residents draw from 100+ occupations (including public services, trades, technology, nightlife and the underworld), 50 fashion archetypes, 29 personality traits, 50+ hobbies, varied body proportions, oval/round/narrow head silhouettes, different eye spacing and colors, nose and mouth shapes, brows, cheek marks, optional facial hair, style-specific accessories, 10 layered garment silhouettes, and individual routines, and 70+ cultural and diaspora heritage backgrounds including Chinese, Dutch, Scottish, German, Portuguese, Spanish, Mexican, Italian, Greek, Jewish diaspora, African and many other communities. Heritage is identity/lore metadata, not a shortcut for assigning facial features or stereotypes; each resident's appearance and wardrobe are independently generated. Walk close and press Q or E to talk.

## Faction bosses and capos

- The Old Quarter is now guarded by the Jade Emperor, Liu: an original Chinese cyber-warlord with a layered historical armor silhouette, tall helmet crest, red-and-gold armor plates, glowing visor, and a high-tech back banner.
- The Jade Emperor has a 90-point boss health pool, a phase-two aggression increase below half health, hard-hitting telegraphed strikes, and a 2,500-credit bounty. Jade guards protect his territory.
- The Neon Jackal and Chrome Saint capos anchor two other rival territories. Each has a 58-point boss health pool, faction-specific cyber armor, phase escalation, and a 1,500-credit bounty.
- Bosses are built from procedural 3D meshes and materials in this prototype; bespoke character models, animation sets, voice acting, and cinematic boss introductions remain future polish work.

## Controls

| Action | Desktop | Touch UI |
|---|---|---|
| Move / steer | WASD / arrow keys | Direction pad |
| Sprint / vehicle boost | Shift | BOOST |
| Jump / VTOL lift | Space / Ctrl | JUMP / LIFT |
| Attack | F | ATTACK |
| Block | Hold G | Hold BLOCK |
| Interact / enter / exit / order | Q or E | INTERACT |
| Cycle a business counter menu | R | SELECT ORDER |
| Complete a selected business order | Q or E | INTERACT |
| Save / load | F6 / F7 | — |
| Train a style | Keys 1–6 | Visit the dojo and interact |
| Look | Mouse | Third-person follow camera |

## Import

1. Install **Godot 4 Standard** (not the .NET build).
2. Download the repository ZIP and extract it.
3. In Godot Project Manager, choose **Import**.
4. Select the extracted folder's `project.godot` file.
5. Choose **Import & Edit**, then press **F6** or **F5**.

## Project status and honest scope

The project has moved beyond the original vertical slice, but it is **not yet a finished full-scale open-world game**. Implemented systems are original procedural GDScript prototypes, not final AAA assets or production-balanced systems. The current work includes the connected career/economy layer, basic law response, city alerts, interiors, traffic, touch vehicle controls and expanded save data. The two-million-resident figure is a virtual identity pool with nearby 3D actor streaming, not two million simultaneously animated characters.

Still required for the full vision: a much larger authored city and district map; fully animated player/NPC rigs and combat; deeper enemy tactics and police dispatch; proper vehicle physics, flight handling and additional vehicle classes; functional mech and companion combat; more story missions, dialogue, cutscenes and branching outcomes; full building interiors and business simulations; exact position, routes, schedule phase, current activity and relationship history for streamed residents; robust Android performance tuning, device testing and export packaging; audio, music, effects, accessibility and final content polish. These must be built and tested in increments. The current GitHub Actions workflow verifies Godot 4.8 project import, GDScript parsing and a headless main-scene launch; it does not certify every gameplay interaction or Android-device performance.

The project uses the Godot 4 Compatibility renderer for broader mobile-device support. No external game engine or Replit project is required.

## Resident art direction

NPCs use an original visual language informed by broad open-world crowd-design principles, graphic-novel shape language, cyberpunk fiction, and real urban-design themes:
- **Grounded city life:** recognizable workwear, commuter outfits, service uniforms, nightlife looks, practical clothing and neighborhood-specific variation.
- **Graphic-novel readability:** strong silhouettes, high-contrast accent colors, expressive hair shapes and readable faction details.
- **Future-city details:** wearable interfaces, utility straps, subtle emissive accessories, techwear and bio-urban/solar-nomad styling.
- **Social variety:** residents span public services, trades, education, care work, business, art, technology, nightlife and fictional underworld roles.
- **Originality:** the game does not reproduce named GTA characters, comic-book characters, actors, or real people. It uses genre-level inspiration and generated fictional identities.

Each resident receives a deterministic appearance profile, occupation, temperament, interests, faction affiliation, short background and a small memory of player interactions. This is a procedural character foundation; bespoke face models, voice acting, advanced animation and persistent world-scale relationship simulation remain future work.

- Live city events now require sustained on-site participation before awarding credits and campaign progress.

- Every third attended public event now awards a 150-credit and 35-XP community milestone bonus.

- Safehouse management terminals let owners upgrade businesses (up to three levels) and recruit up to three employees per location; upgrades raise revenue while employees add revenue and recurring payroll.

- The Afterglow skyline now features twelve named landmark skyscrapers ranging from 72m to 128m, illuminated glass-floor bands, signature crowns and spires, and a raised skyway connecting the high-rise district.
- Afterglow Grand Hotel adds a luxury 24m landmark exterior, an enterable grand lobby, concierge and guest staff, suite lounges, a rooftop sky pool and cabanas, a CITY LINK stop, check-in rewards and a poolside recovery activity.
- The Velvet Circuit adds a large enterable 21+ adult nightlife club with a dedicated stage, show lighting, VIP booths, bar, door host, security, bartender, guests and stylized fully clothed stage performers. It is a fictional nightlife venue with a CITY LINK stop.
- The House of Neon casino adds a gold-and-violet exterior landmark, a dedicated enterable interior, casino host/dealer/VIP staff, slot machines, roulette and blackjack. Games use fictional in-game city credits only, with a 25-credit wager and displayed win/loss outcomes.
- Volt Underground and Silk District Social add two more enterable nightlife venues with dedicated club interiors, DJ booths, dance floors, resident DJs, promoters and event rewards. Afterglow Megadome and Crownline Festival Park add large event destinations with exterior stadium architecture, large enterable arena interiors, tiered seating, stages, giant screens, event staff and attendance rewards; all four venues connect to CITY LINK.

- Neon Commons recreation hub adds two illuminated streetball courts, a skate plaza with collision-enabled ramps, rails, seating, planters and a CITY LINK stop.

- Hotel, casino and Velvet Circuit interiors now include larger stylish adult social crowds with distinct evening-wear colors, hairstyles, VIP guests, pool loungers and nightlife visitors.

- Premium nightlife arrival plazas now add dedicated valet canopies, illuminated venue signage, bollards and landscaped planters outside Afterglow Grand Hotel, House of Neon Casino and The Velvet Circuit.

- Mirage Wellness & Massage is an enterable spa venue with a dedicated CITY LINK stop, reception, three massage treatment stations, therapists and paid recovery services. Each paid treatment restores up to 35 health and 10 XP, with a 45-second recovery cooldown to prevent rapid repeat farming.

- Added three new enterable locations: a fully furnished private residence, the Redline gang hideout with fictional sealed contraband evidence props, and Afterglow Correctional with booking, guards and secure cell blocks.

- Eclipse House is a fictional 21+ adult hospitality venue with a crimson-and-gold exterior, reception, lounge, private suites, adult staff and guests, and a dedicated CITY LINK stop. All interactions are non-explicit and based on consent.

- Jail booking now supports tiered bail (250 credits plus 150 per wanted star), clearing active wanted heat when paid. Eclipse House guests can purchase a VIP lounge reservation for XP and Nightlife Circuit reputation.

- Six interactive street-food vendors now operate across Afterglow: noodle bowls, tacos, grilled fish, chicken skewers, fresh juice and dumplings. Players can buy meals with city credits to restore health, earn XP and build City Services reputation.

- Added AFTERGLOW MOTOR EXCHANGE and AFTERGLOW MARINA, with a purchasable Nighthawk Coupe and the Aqua-Ghost hover-sub yacht. The yacht supports surface cruising, H-key hover mode, C-key submarine dive mode, and Space/Ctrl depth control in the deep-water test zone, plus dedicated HOVER and DIVE touchscreen buttons.

## Expanded cast and visual city pass
- Added 18 named residents across harbor rescue, aviation, architecture, nightlife, street culture, public safety, hospitality and engineering roles, each with an individual routine profile and color identity.
- Added illuminated district gateways, rooftop garden terraces and tall digital wayfinding totems to strengthen the skyline silhouette and make major districts easier to recognize.

## Waterfront Mansion District
- Added three enterable over-water estates: Azure Crown Estate, Palm Regalia Mansion and Neptune Pearl Palace.
- Each landmark includes an elevated platform on support pylons, illuminated glass architecture, private yacht dock, infinity pool and rooftop deck.
- Dedicated interiors include a grand staircase, luxury lounge, dining room, kitchen island, bedroom, indoor pool, cinema and garage display.
- Estate rest and pool interactions award health recovery and progression XP; all three destinations are connected to CITY LINK.


### Tactical hideouts

Entering an interior now marks the player as sheltered from street surveillance. When police are sufficiently far away, wanted heat cools three times faster indoors; stepping back outside restores the normal pursuit cooldown. This is a tactical escape option, not an automatic wanted-level wipe.


The service HUD now refreshes twice per second while the player moves between interiors and streets, showing a HIDEOUT indicator when sheltered so the pursuit tactic is visible during play.


### Combat stamina and guard pressure

Melee strikes and dodges now spend stamina from a shared reserve. Guarding continuously drains stamina and automatically breaks at zero; stamina regenerates when the player is not guarding or dodging. The HUD displays the live stamina reserve so combat decisions are readable on desktop and mobile.

### Civilian witness and police response
- Public violence reports now scale with the number of nearby witnesses and the district's alertness, while retaining one dispatch report per incident cooldown.
- Witness density increases report severity up to a bounded cap; high-watchfulness districts make reports more urgent without generating duplicate calls from every bystander.

### Tactical enemy combat
- Enforcer, flanker, skirmisher, and commander enemies now use distinct strike windups and cooldowns, making their roles readable during close combat.
- Phase-two bosses accelerate their standard strike cadence, reinforcing the existing second-phase difficulty increase.

### Enemy flanking behavior
- Flanker enemies now read the player's movement direction and try to intercept from behind, alternating sides by gang slot to avoid stacking on one approach lane.
- When the player is stationary, flankers use the player's facing direction to choose their approach.

### Commander-led coordinated assaults
- Crew members within a commander's support radius shorten their attack wind-up and cooldown slightly, creating a coordinated pressure spike.
- The cooldown retains a 1.2-second floor, preserving readable defensive windows; commanders and bosses are not modified by this rally bonus.

### Boss phase-two surge attack
- Faction bosses gain a second phase-two special: a cyan ground telegraph warns of a mid-range lunge, with a 0.72-second evade window and a separate cooldown.
- The surge deals 18 damage only if the player remains within its impact radius; its independent timer lets it coexist with the existing shockwave pattern.

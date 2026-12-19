# Changelog

- Added twelve named high-rise landmarks (up to 128m), glass facade lighting, distinctive rooftop crowns and a raised illuminated skyway to create a major Afterglow skyline.

- Added The Velvet Circuit, a large enterable 21+ nightlife club with stage, show lighting, VIP seating, bar, staff and stylized fully clothed performers, plus exterior landmark and CITY LINK stop.

## Unreleased

- Expanded the named resident cast with 18 new characters spanning harbor, aviation, nightlife, civic, creative and technical careers.
- Added a new visual dressing pass with illuminated district gateways, planted rooftop terraces and distant digital landmark totems.


- Added Floodline Marina as a purchasable Harbor Circuit business with recurring revenue, district-sensitive demand, three upgrade tiers and up to three employees.
- Added the P-key business portfolio report and regression coverage for marina purchase, upgrades, staffing, revenue and save/load persistence.


- Added three waterfront story contracts tied to the new mansion and marina district: Crownline Estate, Ghost Yacht and The Last Capo.
- Completing each contract records persistent story intelligence that can be reviewed with F8; added regression coverage for contract rotation, objective completion and archive unlocks.


- Added the House of Neon casino, a new exterior destination and enterable interior with casino staff, slot machines, roulette and blackjack. All games use fictional city credits only, with a 25-credit wager, balance check and randomized in-game payouts.

## Unreleased

- Added Volt Underground and Silk District Social as enterable clubs with distinct interiors, DJ booths, dance floors, nightlife staff and visit rewards.
- Added Afterglow Megadome and Crownline Festival Park as large event venues, with exterior stadium architecture, large enterable arena interiors, tiered seating, stages, screens, staff and attendance rewards. Added four CITY LINK stops.

## Unreleased

- Added Neon Commons, a public recreation hub with dual streetball courts, skate obstacles, seating, plaza lighting and a new CITY LINK stop.

## Unreleased

- Added the Eastern Floodline waterfront promenade, three collision-enabled public piers, neon edge lighting, and a landscaped West Greenway with tree groves and rest areas.
9 — Citywide faction boss network

- Expanded the criminal empire roster from three to five named district bosses, extending major boss encounters into the Old Quarter and Skygarden Heights as well as the existing Neon Market, Harbor Circuit and Glassline territories.
- Added Iron Veil and Skygarden Oracle capos with their elite guards; each district stronghold is supported by a local faction crew.
- Fixed player melee boss-health scaling so large health pools display correctly, and made companion takedowns use boss bounties and boss-specific HUD feedback.
- Added regression checks for the wider boss roster, all-district coverage and melee/companion boss-health handling.

## 2026-12-19 — Faction capos and the Jade Emperor boss

- Added three named faction bosses across rival city territories: the Jade Emperor (Liu), the Neon Jackal capo, and the Chrome Saint capo. Jade guards protect the warlord's stronghold.
- Built the Jade Emperor's procedural ancient-warrior-meets-future-tech costume with layered chest armor, gold shoulder guards, a tall helmet crest, illuminated cyber visor, and a back banner.
- Added distinct cyber-armor silhouettes for the other capos, boss-scale health bars, larger health pools, phase-two aggression, stronger telegraphed attacks, and faction boss bounties.
- Added regression checks for boss rosters, visual armor components, phase escalation, damage scaling, and rewards.

# Changelog

## 2026-12-19 — Expanded city exploration and destinations
- Expanded the connected procedural city footprint to 320m x 320m and added additional avenue corridors and building blocks.
- Added six named, enterable destinations: Pixel Palace Arcade, Afterhours Club, Turbo Works Garage, Night Market Food Hall, Future Forms Gallery and Skyline Rooftop Lounge.
- Built distinct interiors with local NPC roles, venue dressing and activity/reward interactions.
- Increased nearby resident streaming capacity to 112 desktop actors and 48 mobile actors, with wider exploration coverage.
- Added regression checks for the expanded map, destination entrances, interior definitions and resident budgets.

## 2026-12-19 — Living district economy
- Added independent demand cycles for all six city districts, combining a changing market pulse with local territory influence.
- Connected live demand to player-owned business revenue and persisted market conditions across save/load.
- Added an in-game MARKET HUD action and M-key shortcut for viewing district demand and payout rates.
- Added regression coverage for demand bounds, revenue effects and save/load persistence.

## 0.3.0 - Playable vertical-slice rebuild
- Replaced the fragmented prototype scene graph with a single, coherent playable entry scene.
- Rebuilt the third-person player controller and touch input layer.
- Added a collision-enabled procedural city, three basic enemy actors, melee combat, an opening mission and credit/store interactions.
- Added a Godot headless import and scene-start workflow.
- Removed disconnected prototype scripts from the active project tree.

## 0.2.0 - Vehicle and flight prototype
- Added first-pass vehicle, crowd, district and commerce experiments.

## 0.4.0 - Two-million resident population foundation
- Added deterministic identities for a virtual population of 2,000,000 residents.
- Added a nearby 3D resident streamer with a 36-actor cap, distance-based unloading, and regeneration as the player explores.
- Expanded generated professions to include civic services, skilled trades, technology, nightlife, law enforcement and fictional underworld roles.
- Kept the existing 18 authored residents and removed the old 72-actor always-loaded crowd.


## 2026-12-18 — Resident design expansion

- Expanded procedural resident fashion from 12 to 30 original style archetypes, spanning streetwear, workwear, nightlife, future-tech, subcultures and experimental fashion.
- Added stylized facial features and style-specific accessories including caps, smart glasses, headphones, utility packs, shoulder pieces, collars and straps.
- Kept resident appearance deterministic by generated identity so an individual keeps a consistent look when recreated.


## 2026-12-18 — Expanded city character population

- Expanded resident job selection across public services, education, healthcare, skilled trades, transport, hospitality, creative work, science, business and fictional underworld careers.
- Added broader name pools, personality traits and hobbies to increase identity combinations.
- Added randomized height, overall build, shoulder width, torso width and leg proportions so crowds have more varied silhouettes.
- Residents remain procedurally generated and fictional; the 2,000,000 figure is a virtual identity population, with nearby characters streamed as 3D actors.


## 2026-12-18 — Facial and wardrobe variety

- Added deterministic head-shape, eye-spacing, eye-color, nose, mouth, brow and cheek-detail variation.
- Added optional moustaches, goatees and sideburns, plus varied ears and facial proportions.
- Added ten mix-and-match clothing silhouettes including hoodies, long coats, vests, shirts and ties, utility rigs, ponchos, aprons, armor panels and layered jackets.
- Kept face and clothing generation tied to each resident's identity seed so streamed residents retain their appearance.


## 2026-12-19 — Dynamic city weather

- Added a rotating clear/rain/storm/industrial-haze weather director connected to the live city environment.
- Added a single GPU rain emitter that follows the player and scales its particle budget for mobile.
- Added storm lightning flashes and weather-driven fog/light color changes.
- Added automated source-level coverage for weather states, effects, mobile scaling and world integration.


## 2026-12-19 — Streamed resident continuity

- Resident save records now preserve position, facing, home/work/social destinations, daily schedule phase, activity state, walking speed, temperament, relationship and player-action memories.
- Returning streamed residents resume from their prior state instead of being relocated and assigned a fresh routine.
- Added a runtime round-trip test for resident state restoration and JSON-safe vector serialization.


## 2026-12-19 — Weather-reactive residents

- Added weather awareness to the streamed citizen population.
- Rain and storms send non-panicked, non-event-attending residents toward their nearest personal shelter destination.
- Storms trigger a faster shelter response; clear and haze conditions return residents to their normal schedules.
- Added deterministic umbrella props to a portion of the population and periodic synchronization for newly streamed residents.
- Added automated coverage for citizen weather behavior and weather-director integration.


## 2026-12-19 — Police dispatch stability

- Removed a duplicate dispatch timer declaration from the city services controller so police surveillance and dispatch timing share one authoritative clock.
- Added an automated regression check to prevent the duplicate declaration from returning.


## 2026-12-19 — Persistent civilian witness behavior

- Civilians who witness player violence now retain a specific memory of the incident, become less trusting of the player, and update their known player-action history.
- Connected the witness response to the existing civilian fear and police-reporting systems, so residents can remember the player after leaving and re-entering the streamed world.
- Added a regression test for the witness-memory integration.


## 2026-12-19 — Witness-led police investigations

- Civilian crime reports now transmit the incident location to city dispatch instead of only increasing wanted heat.
- Patrol units initialize their search from the last reported incident location, allowing them to investigate where violence was witnessed if the player has already moved away.
- Added runtime coverage for witness report capture, dispatch location retention and wanted-heat activation.


## 2026-12-19 — Adaptive crowd performance

- Added platform-aware resident streaming budgets: up to 96 nearby full 3D residents on desktop and 42 on mobile.
- Reduced mobile stream and despawn radii to control active physics, animation and rendering work on handheld devices.
- Preserved a wider despawn radius than stream radius to reduce repeated spawn/despawn popping at the boundary.
- Added runtime coverage for platform budget selection and streaming-radius safety.


## 2026-12-19 — Police scene response and event presentation

- Witness-led patrols now stage around the reported incident location, not directly beside the fleeing player, while retaining the reported last-known position for their search.
- Neighborhood event beacons now float subtly, rotate and pulse their neon platforms to make live event locations easier to notice in the city.
- Added regression coverage for crime-scene staging and animated event beacon behavior.


## 2026-12-19 — Living faction reputation

- District activities now affect faction standing as well as territory influence.
- Street combat builds Afterglow Crew recognition; helping residents improves City Services standing; live events build Nightlife Circuit standing; missions strengthen the local district faction.
- Public crime raises Underworld Network recognition while reducing City Services reputation.
- Added regression checks for reputation changes caused by combat, civilian assistance and crime.


## 2026-12-19 — District-aware crime response

- Community-backed districts make public crime more visible, increasing the initial wanted-heat response by 25%.
- Gang-dominated districts reduce the initial civic reporting response by 25%, reflecting weaker local trust in authorities.
- Added regression coverage for both district conditions and their wanted-heat outcomes.


## 2026-12-19 — Territory-aware resident conversations

- Active residents now receive the live control tier for their home district as territory signage refreshes.
- Conversations react to gang-dominated, contested, locally influenced, community-backed and secured neighborhoods.
- Dialogue updates only when a district's control tier changes, avoiding repeated state churn.
- Added regression checks for resident dialogue and world-to-citizen synchronization.


## 2026-12-19 — Territory-aware pedestrian routines

- Residents now change their social confidence and street watchfulness when neighborhood control shifts.
- Gang-dominated districts bias idle behavior toward scanning the street; community-backed districts encourage greetings; secured districts encourage more neighbor interaction.
- Added regression coverage for the behavior changes across territory tiers.


## 2026-12-19 — Natural resident head movement

- Added an independently animated head pivot so pedestrians make subtle idle look-arounds rather than holding a fixed stare.
- Head scanning is reduced while residents chat or use a phone and becomes more pronounced in tense neighborhoods.
- Added regression checks for the new animation hook.


## 2026-12-19 — Commercial presentation and campaign expansion

- Added visible rotating road wheels and dynamic brake lamps to ambient traffic; rear lights brighten as vehicles slow for signals or pedestrians.
- Expanded reusable interiors with location-specific storefront racks and garments, technology terminals, clinic beds and monitors, black-market supply crates, and dojo training mats.
- Added six further main-story chapters using the existing tested progression objectives, extending the campaign beyond the original 17 missions.
- Added regression checks for traffic presentation, interior dressing, and the new campaign chapters.


## 2026-12-19 — Traffic following correction

- Corrected ambient traffic iteration so every vehicle passes its own array index into the same-lane following-distance check.
- This prevents a stale loop index from excluding the wrong vehicle and weakening car-following behavior.
- Added a regression assertion for the per-vehicle index path.


## 2026-12-19 — Expanded wearable fashion and store progression

- Expanded the clothing store from one outfit to six purchasable looks: Neon Runner, Harbor Deck, Solar Nomad, Chrome Minimal, Nightlife Circuit and Foundry Utility.
- Added distinct player-worn jacket silhouettes, material finishes and luminous trim for each outfit.
- Kept purchases in the shared inventory/equipment system so store ownership and the player's visible outfit stay synchronized.
- Added runtime coverage for catalog entries, outfit creation and changing between purchased looks.

- Fixed store browsing so an owned or unaffordable selection advances to the next catalog item after confirmation instead of trapping the player.
- Added runtime coverage for moving past an already-owned clothing item.


## 2026-12-19 — Outfit swap regression fix

- Fixed outfit replacement to synchronously remove both the previous jacket mesh and its accent trim before creating the next look.
- Prevented duplicate named trim nodes during rapid equipment changes in the same frame.
- Expanded the runtime outfit test to cover repeated same-frame outfit swaps and verify exactly one trim remains.


## 2026-12-19 — Clinic treatment economy

- Converted the clinic counter from unlimited free healing to a 40-credit treatment transaction that restores up to 65 health.
- Full-health visits do not charge the player, and insufficient funds do not change credits or health.
- Added runtime coverage for successful treatment, unnecessary treatment prevention and insufficient-credit handling.


## 2026-12-19 — Black market catalog progression

- Replaced the fixed black-market purchase chain with a four-item browsable catalog: access, robotic K9 companion, cyberdeck and safehouse key.
- Reused the same two-step selection/confirmation and shared purchase transaction as the clothing and technology stores.
- Owned or unaffordable black-market items now advance to the next selection rather than trapping the player.
- Added runtime regression coverage for advancing past an already-owned cyberdeck.


## 2026-12-19 — Populated business interiors

- Added three visible procedural people to each of the five reusable interiors: clothing, technology, clinic, black market and dojo.
- Added role-specific labels and uniform accents for consultants, shoppers, technicians, couriers, medical staff, patients, brokers, buyers, lookouts, instructors and students.
- Added low-amplitude idle bobbing and subtle head scanning to keep interior actors from appearing frozen.
- Added runtime coverage for all 15 actors, their visible body/head/role nodes and their idle motion.


## 2026-12-19 — Interior staff dialogue

- Added distinct welcome lines for the clothing consultant, technology specialist, clinic medic, black-market broker and dojo instructor.
- Displayed the role-specific greeting when the player enters each business.
- Added runtime checks that all five locations provide distinct dialogue from the correct staff role.


## 2026-12-19 — Interior customer movement

- Added procedural arms and legs to interior workers and visitors.
- Staff remain near their service stations while customers and visitors make small ambient movements around their assigned area.
- Added subtle alternating limb motion, head scanning and breathing-like body movement.
- Extended the runtime test to verify limb geometry and customer movement configuration.


## 2026-12-19 — Meetable business contacts

- Moved each business's staff contact to a dedicated side position so the player can approach them separately from the service counter.
- Added first-meeting dialogue and one-time contact rewards: 30 credits and 20 experience per business.
- Contact introductions advance the campaign's talk objective; repeat visits provide a short return greeting without repeat rewards.
- Added runtime tests for first-meeting rewards, repeat-visit protection and independent contact tracking.


## 2026-12-19 — Business service side contracts

- Added repeatable side-contract objectives for completing purchases, clinic treatments and dojo training sessions.
- Successful business services advance the active business contract; failed or duplicate purchases do not.
- Added two business-focused contract variants with distinct targets and rewards.
- Persisted the list of met business contacts in career save data so introductions and one-time rewards survive save/load.
- Added runtime tests for contract progression, failed-purchase protection, reward payout and contact persistence.


## 2026-12-19 — Active business customer journeys

- Interior customers now cycle through visible browsing, queueing, service and leaving states instead of only wandering in place.
- Customer state labels update in-world and transition counters support deterministic runtime testing.
- Kept ambient customer activity separate from the player's economy: background shoppers never spend player credits or alter inventory.
- Added runtime coverage for the complete customer journey and economy isolation.



## 2026-12-19 — Physical customer service journeys

- Changed interior shoppers from state-label-only cycles into visible movement between browsing areas, the service queue, the counter and the exit.
- Added distinct queue and service positions for each visitor so two customers do not occupy the same counter spot.
- Kept ambient visits presentation-only; they do not spend player credits or alter inventory.
- Expanded runtime checks to verify customer destinations move toward the counter and then toward the exit.


## 2026-12-19 — Persistent business contact familiarity

- Business contacts now track how many times the player has visited each person.
- Return dialogue changes as familiarity grows instead of repeating one identical greeting forever.
- Contact visit counts are included in career save data and restored safely for older saves that do not contain the field.
- Added runtime coverage for repeat visits and multi-cycle save/load persistence.


## 2026-12-19 — Relationship-aware civilian dialogue

- Added five readable resident relationship tiers: hostile, distrustful, neutral, friendly and trusted.
- Civilian greetings now use relationship-specific responses at the stronger positive and negative tiers while retaining personality dialogue for neutral interactions.
- Added runtime coverage for relationship changes after help and repeated threats, plus dialogue reactions.


## 2026-12-19 — Persistent resident friendships

- Residents now track social bonds with named neighbors, progressing from acquaintance to friend and close friend.
- Successful ambient conversations strengthen bonds reciprocally and add neighborhood memories after familiarity develops.
- Social bond dictionaries are saved with streamed resident records and restored with a safe empty default for older saves.
- Added runtime tests for friendship progression and close-friend thresholds.


## 2026-12-19 — Friends gather together at city events

- Residents with established friendship bonds now seek out friends already attending the same public event.
- Friends gather around one another rather than choosing entirely independent event positions; unrelated events remain separate.
- Added runtime checks for same-event friend gathering and event isolation.


## 2026-12-19 — Close friends travel together

- Close friends nearby and on the same daily routine phase now choose destinations around the same route target, with a small personal offset to avoid walking in a single line.
- Residents on different schedule phases, distant residents, and acquaintances retain independent destinations.
- Added runtime regression coverage for shared and independent routes.


## 2026-12-19 — District-specific nightlife routines

- Night markets, clubs, entertainment zones and nightlife districts now bias idle residents toward dancing, listening to music, filming clips, eating and socializing.
- Social interactions are more likely in those districts, while ordinary districts retain their existing activity mix.
- Added regression checks for nightlife district recognition.


## 2026-12-19 — Friends react to danger together

- Nearby residents with established friendship bonds now react when a friend is threatened, moving away from the danger and remembering the incident.
- The response is limited by friendship and proximity; it does not spread indiscriminately to unrelated bystanders.
- Added regression coverage for friend and stranger behavior.


## 2026-12-19 — Bound friend danger alerts

- Separated a resident's direct flee response from friend-alert propagation so a single incident cannot recursively cascade through an entire friendship network.
- Strengthened the runtime regression test to place residents in a live scene tree and verify a bonded friend flees while an unrelated stranger does not.


## 2026-12-19 — Coordinated street-crew attack cadence

- Added a shared attack cadence so nearby gang members stagger their attack wind-ups instead of all striking on the same frame.
- Preserved each enemy's individual cooldown and visible wind-up telegraph while creating clearer dodge and block windows.
- Added regression coverage for the shared cadence gate and its bounded stagger interval.


## 2026-12-19 — Coordinated police radio search

- Patrol units that reacquire the suspect now broadcast the latest position through a shared dispatch location.
- Officers that lose sight use the shared last-known position as the center of their search sweep, instead of investigating only their own stale sighting.
- Dispatch initializes the shared position for pursuits that begin without a civilian witness report.
- Added regression coverage for radio-position updates, lost-sight handoff and initial dispatch state.


## 2026-12-19 — Distinct street-crew combat roles

- Redline runners now use wider, faster flanking approaches instead of following the same path as every melee enemy.
- Null Syndicate scouts use lateral skirmishing movement while closing, making their approach less predictable.
- Chrome Serpent lieutenants receive a distinct commander role and movement profile.
- Kept the existing attack wind-up and shared crew cadence intact; added regression coverage for role assignment and movement differences.


## 2026-12-19 — Gang commander rally support

- Chrome Serpent lieutenants now provide a nearby rally effect to standard crew enforcers.
- Enforcers within 10 meters of a living commander move 20% faster, creating a more coordinated push without changing flankers' or skirmishers' specialist movement.
- Added regression coverage for commander detection radius and the movement-speed bonus.


## 2026-12-19 — Wanted-level police containment

- Android patrol squads now widen their surrounding positions as wanted heat rises, covering more escape lanes at higher levels.
- Kept robotic K9 units on direct tracking behavior while human-sized patrol units use the expanding containment ring.
- Added regression checks for the wanted-level radius formula and its use by patrol positioning.


## 2026-12-19 — Distinct robotic K9 pursuit pressure

- Robotic K9 units now close faster, strike from a slightly longer range and use a shorter attack interval than android patrol officers.
- K9 hits have their own combat source label and a higher wanted-level-scaled damage profile; blocking and dodge protections still apply.
- Added regression checks for K9 strike reach, damage scaling and combat attribution.


## 2026-12-19 — Advanced combat side contracts

- Expanded the repeatable side-contract rotation with CREW BREAKER (five hostile crew defeats, 600 credits) and DISTRICT PEACEKEEPER (eight defeats, 950 credits).
- Both contracts use the existing combat-victory progression and reward pipeline, so they persist and pay out consistently with other contracts.
- Added progression tests for both targets, rotation order and exact reward totals.


## 2026-12-19 — Rival faction reputation consequences

- Defeating named hostile crew members now affects their faction's reputation instead of granting only a generic combat reward.
- Redline, Null Syndicate, Iron Veil and Chrome Serpent defeats reduce the defeated faction's standing while the player's Afterglow Crew reputation still increases.
- Combat experience, mission progress and side-contract progress continue through the existing victory pipeline.
- Added regression coverage for rival-faction penalties and preserved combat rewards.


## 2026-12-19 — Timed three-hit combat combo

- Player attacks now chain into a three-step combo when follow-up strikes land inside a 1.05-second continuation window.
- The second hit gains 25% damage and the third finisher gains 60% damage; the finisher also has a slightly longer recovery.
- Combo state resets after the continuation window expires, and the HUD feedback identifies follow-up combo hits.
- Added runtime coverage for combo step progression and damage multipliers.


## 2026-12-19 — Combo finisher impact feedback

- Follow-up combo hits now apply progressively stronger knockback, with the third strike adding a small vertical launch for a more readable finisher.
- Added regression assertions for the combo-scaled horizontal and vertical impact values.


## 2026-12-19 — Meaningful city event participation

- City event rewards now require the player to remain within the event area for eight continuous seconds instead of granting an instant reward for briefly passing through.
- Leaving the event radius resets the attendance timer; each event can still reward the player only once.
- Added regression checks for timed attendance, leaving-area reset and campaign reward integration.


## 2026-12-19 — Community event attendance milestones

- Attending every third live city event now grants a recurring COMMUNITY REGULAR milestone: 150 credits and 35 XP.
- The milestone uses the existing saved event-attendance total, so progress survives loading without a separate streak counter.
- Added regression checks for the three-event threshold and exact bonus rewards.


## 2026-12-19 — Public event neighborhood networking

- Residents who attend the same live event now form reciprocal social bonds when they physically gather within 4.5 meters.
- Each pair can gain only one introduction bond per event session; the tracker resets when attendance ends, preventing per-frame relationship farming.
- New acquaintances remember where they met, connecting public gatherings to the persistent resident friendship system.
- Stationary attendees who meet now become mutual conversation partners and use the existing animated chat pose, instead of only gaining invisible relationship points.
- Added runtime regression coverage for reciprocal introductions, duplicate prevention from either attendee, and event isolation.
- Canonicalized resident-pair keys and marked both attendees atomically so alternating physics updates cannot award duplicate introductions.

- Added Afterglow Grand Hotel: a skyline-side luxury hotel with an enterable lobby, staffed guest spaces, suite lounges, rooftop sky pool, cabanas, CITY LINK access and playable check-in/pool rewards.

- Expanded hospitality and nightlife crowds with additional adult social guests and stylized evening outfits at Afterglow Grand Hotel, House of Neon Casino and The Velvet Circuit.

- Added three premium nightlife valet arrival plazas with illuminated canopies, bollards, signage and landscaped edges for the Grand Hotel, casino and Velvet Circuit.

- Added Mirage Wellness & Massage, a new neon spa with a dedicated interior, reception, three massage tables, ambient guests and a 60-credit treatment that restores up to 35 health and grants 10 XP.

- Added Afterglow Residence (living room, kitchen, dining area and bedroom), Redline Safe Den (gang hideout and sealed fictional contraband props), and Afterglow Correctional (booking desk, guard station and three secure cells), each with a dedicated interior, exterior and CITY LINK stop.

- Added Eclipse House, a 21+ adult hospitality venue with dedicated exterior/interior, reception, lounge, private suites, adult NPC staff and guests, and CITY LINK access.

- Added playable correctional bail settlement with wanted-level-scaled pricing and a paid Eclipse House VIP reservation that advances XP and Nightlife Circuit reputation.

- Added six roadside food stands with distinct menus, neon stall builds, purchase prompts through the interact key, health restoration, XP and City Services reputation rewards.

- Added a premium car dealership, marina boathouse, launch pier and deep-water basin. Players can purchase a Nighthawk Coupe or Aqua-Ghost hover-sub yacht; yacht controls include surface travel, hover mode and submarine diving, with dedicated touchscreen controls.

- Added three enterable luxury waterfront mansions with private yacht docks, infinity pools, rooftop decks and custom interiors.

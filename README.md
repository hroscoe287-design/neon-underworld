# NEON UNDERWORLD

A Godot 4, GDScript-only 3D open-world action-game foundation. This repository has been rebuilt as a **playable vertical slice**, rather than a collection of disconnected feature demonstrations.

## Playable in this build

- Third-person player movement, sprinting, jumping, camera look and touch movement controls.
- A procedural neon city block with roads, collision-enabled buildings, skyline lighting and labeled landmarks.
- Three hostile street characters with simple chase behavior, health and melee combat.
- A short opening mission: find the blue marker, start the job, defeat the street crew and return to complete it.
- A credit reward loop and two working proximity-based store interactions.
- On-screen Android-friendly attack, jump, block and interact controls.
- A drivable neon sports car and a pilotable VTOL aircraft, with separate follow cameras, boost, steering and vertical flight controls.
- A scalable **2,000,000-resident city population** generated from deterministic resident identities. The city keeps only 18 hand-authored named residents plus up to 36 nearby streamed 3D residents active at once; distant residents remain lightweight virtual identities instead of thousands or millions of scene nodes. Generated residents draw from 100+ occupations (including public services, trades, technology, nightlife and the underworld), 50 fashion archetypes, 29 personality traits, 50+ hobbies, varied body proportions, oval/round/narrow head silhouettes, different eye spacing and colors, nose and mouth shapes, brows, cheek marks, optional facial hair, style-specific accessories, 10 layered garment silhouettes, and individual routines, and 70+ cultural and diaspora heritage backgrounds including Chinese, Dutch, Scottish, German, Portuguese, Spanish, Mexican, Italian, Greek, Jewish diaspora, African and many other communities. Heritage is identity/lore metadata, not a shortcut for assigning facial features or stereotypes; each resident's appearance and wardrobe are independently generated. Walk close and press Q or E to talk.

## Controls

| Action | Desktop | Touch UI |
|---|---|---|
| Move | WASD / arrow keys | Direction pad |
| Sprint | Shift | — |
| Jump | Space | JUMP |
| Attack | F | ATTACK |
| Block | Hold G | Hold BLOCK |
| Interact | Q or E | INTERACT |
| Look | Mouse | Third-person follow camera |

## Import

1. Install **Godot 4 Standard** (not the .NET build).
2. Download the repository ZIP and extract it.
3. In Godot Project Manager, choose **Import**.
4. Select the extracted folder's `project.godot` file.
5. Choose **Import & Edit**, then press **F6** or **F5**.

## Project status and honest scope

This is a playable first slice, not a finished commercial-scale open-world game. The city, player controller, opening combat encounter, mission step, credit rewards and store interactions are implemented with original procedural geometry and GDScript. This build also includes basic drivable-car and pilotable-VTOL prototypes, a versioned local save/load system (F6/F7 on desktop), and short NPC interaction memories. Character animation, voice, full traffic simulation, deep persistent NPC social networks, complete enterable interiors, branching story content, advanced combat styles, police/underworld systems and final Android packaging remain future work. Those should be added in tested increments on top of this stable foundation.

The project targets Godot 4.x and uses the Compatibility renderer for broader mobile-device support. The two-million figure is the virtual city population capacity, not two million simultaneously animated 3D actors. A GitHub Actions workflow runs a headless Godot editor import check on pushes and pull requests.

## Resident art direction

NPCs use an original visual language informed by broad open-world crowd-design principles, graphic-novel shape language, cyberpunk fiction, and real urban-design themes:
- **Grounded city life:** recognizable workwear, commuter outfits, service uniforms, nightlife looks, practical clothing and neighborhood-specific variation.
- **Graphic-novel readability:** strong silhouettes, high-contrast accent colors, expressive hair shapes and readable faction details.
- **Future-city details:** wearable interfaces, utility straps, subtle emissive accessories, techwear and bio-urban/solar-nomad styling.
- **Social variety:** residents span public services, trades, education, care work, business, art, technology, nightlife and fictional underworld roles.
- **Originality:** the game does not reproduce named GTA characters, comic-book characters, actors, or real people. It uses genre-level inspiration and generated fictional identities.

Each resident receives a deterministic appearance profile, occupation, temperament, interests, faction affiliation, short background and a small memory of player interactions. This is a procedural character foundation; bespoke face models, voice acting, advanced animation and persistent world-scale relationship simulation remain future work.
